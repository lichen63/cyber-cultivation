import Foundation

/// Represents a single holiday or adjustment workday entry.
struct HolidayEntry {
  let date: String
  let name: String
  let kind: HolidayKind

  enum HolidayKind: String, Decodable {
    case statutoryHoliday
    case workingAdjustmentDay
  }
}

/// Loads and queries Chinese statutory holidays and adjustment workdays.
/// Priority: online API (holiday-cn CDN → timor.tech fallback) → disk cache → bundled JSON fallback.
class HolidayService {
  static let shared = HolidayService()

  /// In-memory cache: year -> (dateString -> HolidayEntry)
  private var memoryCache: [Int: [String: HolidayEntry]] = [:]
  /// Track years currently being fetched to avoid duplicate requests (guarded by fetchLock)
  private var fetchingYears: Set<Int> = []
  private let fetchLock = NSLock()
  private let dateFormatter: DateFormatter
  /// Cache expiry: 30 days
  private let cacheMaxAge: TimeInterval = 30 * 24 * 3600
  /// Network request timeout in seconds
  private let requestTimeout: TimeInterval = 15
  private let holidayCNBaseURL = "https://cdn.jsdelivr.net/gh/NateScarlet/holiday-cn@master"
  private let timorBaseURL = "https://timor.tech/api/holiday/year"
  /// Callback when holiday data is loaded asynchronously
  var onDataUpdated: (() -> Void)?

  private init() {
    dateFormatter = DateFormatter()
    dateFormatter.calendar = Calendar(identifier: .gregorian)
    dateFormatter.locale = Locale(identifier: "en_US_POSIX")
    dateFormatter.timeZone = TimeZone(secondsFromGMT: 8 * 3600)
    dateFormatter.dateFormat = "yyyy-MM-dd"
  }

  /// Returns the holiday entry for a given date, or nil.
  func holidayInfo(for date: Date) -> HolidayEntry? {
    let gregorian = Calendar(identifier: .gregorian)
    let year = gregorian.component(.year, from: date)
    let dateString = dateFormatter.string(from: date)

    let yearData = holidays(forYear: year)
    return yearData[dateString]
  }

  /// Returns all holidays for a year (synchronous: memory → disk cache → bundled).
  /// Also kicks off an async online fetch if disk cache is stale/missing.
  func holidays(forYear year: Int) -> [String: HolidayEntry] {
    if let cached = memoryCache[year] {
      return cached
    }

    // Try disk cache first; still refresh asynchronously if the cache is stale
    if let diskData = loadFromDiskCache(forYear: year) {
      memoryCache[year] = diskData
      fetchFromAPIIfNeeded(year: year)
      return diskData
    }

    // Try bundled JSON
    let bundled = loadFromBundle(forYear: year)
    if !bundled.isEmpty {
      memoryCache[year] = bundled
    }

    // Kick off async fetch from online API
    fetchFromAPIIfNeeded(year: year)

    return bundled
  }

  /// Prefetch holiday data for the given years (call when calendar is shown).
  func prefetch(years: [Int]) {
    for year in years {
      fetchFromAPIIfNeeded(year: year)
    }
  }

  // MARK: - Online API (holiday-cn CDN with timor.tech fallback)

  private func beginFetch(forYear year: Int) -> Bool {
    fetchLock.lock()
    defer { fetchLock.unlock() }
    if fetchingYears.contains(year) {
      return false
    }
    fetchingYears.insert(year)
    return true
  }

  private func endFetch(forYear year: Int) {
    fetchLock.lock()
    fetchingYears.remove(year)
    fetchLock.unlock()
  }

  private func makeRequest(url: URL) -> URLRequest {
    // Ignore URLCache so empty responses for newly-announced years are not
    // pinned for hours; HolidayService manages its own 30-day disk cache.
    URLRequest(
      url: url,
      cachePolicy: .reloadIgnoringLocalCacheData,
      timeoutInterval: requestTimeout
    )
  }

  private func applyFetchedEntries(_ entries: [String: HolidayEntry], forYear year: Int) {
    saveToDiskCache(entries: entries, forYear: year)
    DispatchQueue.main.async {
      self.memoryCache[year] = entries
      self.onDataUpdated?()
    }
  }

  private func fetchFromAPIIfNeeded(year: Int) {
    // Skip if disk cache is fresh
    if isDiskCacheFresh(forYear: year) { return }

    guard beginFetch(forYear: year) else { return }

    fetchFromHolidayCN(year: year) { [weak self] entries in
      guard let self = self else { return }
      if let entries = entries {
        self.applyFetchedEntries(entries, forYear: year)
        self.endFetch(forYear: year)
        return
      }

      // Fall back to timor.tech if jsDelivr/holiday-cn is unavailable
      self.fetchFromTimor(year: year) { [weak self] fallbackEntries in
        guard let self = self else { return }
        defer { self.endFetch(forYear: year) }
        if let fallbackEntries = fallbackEntries {
          self.applyFetchedEntries(fallbackEntries, forYear: year)
        }
      }
    }
  }

  private func fetchFromHolidayCN(
    year: Int,
    completion: @escaping ([String: HolidayEntry]?) -> Void
  ) {
    guard let url = URL(string: "\(holidayCNBaseURL)/\(year).json") else {
      completion(nil)
      return
    }

    let task = URLSession.shared.dataTask(with: makeRequest(url: url)) { [weak self] data, response, error in
      if let error = error {
        NSLog("HolidayService: holiday-cn request failed for \(year): \(error.localizedDescription)")
        completion(nil)
        return
      }

      guard let httpResponse = response as? HTTPURLResponse,
        httpResponse.statusCode == 200,
        let data = data
      else {
        let status = (response as? HTTPURLResponse)?.statusCode ?? -1
        NSLog("HolidayService: holiday-cn returned HTTP \(status) for \(year)")
        completion(nil)
        return
      }

      guard let parsed = self?.parseHolidayCNResponse(data: data) else {
        NSLog("HolidayService: Failed to parse holiday-cn response for \(year)")
        completion(nil)
        return
      }

      completion(parsed)
    }
    task.resume()
  }

  private func fetchFromTimor(
    year: Int,
    completion: @escaping ([String: HolidayEntry]?) -> Void
  ) {
    guard let url = URL(string: "\(timorBaseURL)/\(year)/") else {
      completion(nil)
      return
    }

    let task = URLSession.shared.dataTask(with: makeRequest(url: url)) { [weak self] data, response, error in
      if let error = error {
        NSLog("HolidayService: timor.tech request failed for \(year): \(error.localizedDescription)")
        completion(nil)
        return
      }

      guard let httpResponse = response as? HTTPURLResponse,
        httpResponse.statusCode == 200,
        let data = data
      else {
        let status = (response as? HTTPURLResponse)?.statusCode ?? -1
        NSLog("HolidayService: timor.tech returned HTTP \(status) for \(year)")
        completion(nil)
        return
      }

      guard let parsed = self?.parseTimorResponse(data: data, year: year) else {
        NSLog("HolidayService: Failed to parse timor.tech response for \(year)")
        completion(nil)
        return
      }

      completion(parsed)
    }
    task.resume()
  }

  /// Parse the NateScarlet/holiday-cn JSON response into our HolidayEntry format.
  private func parseHolidayCNResponse(data: Data) -> [String: HolidayEntry]? {
    guard let decoded = try? JSONDecoder().decode(HolidayCNResponse.self, from: data) else {
      return nil
    }

    var result: [String: HolidayEntry] = [:]
    for day in decoded.days {
      let kind: HolidayEntry.HolidayKind = day.isOffDay ? .statutoryHoliday : .workingAdjustmentDay
      let name: String
      if day.isOffDay {
        name = day.name
      } else {
        name = day.name.hasSuffix("调休上班") ? day.name : "\(day.name)调休上班"
      }
      result[day.date] = HolidayEntry(date: day.date, name: name, kind: kind)
    }

    return result.isEmpty ? nil : result
  }

  /// Parse the timor.tech API response into our HolidayEntry format.
  private func parseTimorResponse(data: Data, year: Int) -> [String: HolidayEntry]? {
    guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let code = json["code"] as? Int, code == 0,
      let holidays = json["holiday"] as? [String: Any]
    else {
      return nil
    }

    var result: [String: HolidayEntry] = [:]

    for (_, value) in holidays {
      guard let info = value as? [String: Any],
        let dateStr = info["date"] as? String,
        let name = info["name"] as? String,
        let isHoliday = info["holiday"] as? Bool
      else {
        continue
      }

      let kind: HolidayEntry.HolidayKind = isHoliday ? .statutoryHoliday : .workingAdjustmentDay
      // Clean up name: "元旦后补班" → "元旦"
      let cleanName: String
      if !isHoliday {
        cleanName = name
          .replacingOccurrences(of: "前补班", with: "调休上班")
          .replacingOccurrences(of: "后补班", with: "调休上班")
      } else {
        cleanName = name
      }

      result[dateStr] = HolidayEntry(date: dateStr, name: cleanName, kind: kind)
    }

    return result.isEmpty ? nil : result
  }

  // MARK: - Disk Cache

  private var cacheDirectory: URL {
    let appSupport =
      FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
      ?? FileManager.default.temporaryDirectory
    let dir = appSupport.appendingPathComponent("CyberCultivation/holiday-cache", isDirectory: true)
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir
  }

  private func cacheFileURL(forYear year: Int) -> URL {
    cacheDirectory.appendingPathComponent("holidays-\(year).json")
  }

  private func isDiskCacheFresh(forYear year: Int) -> Bool {
    let fileURL = cacheFileURL(forYear: year)
    guard let attrs = try? FileManager.default.attributesOfItem(atPath: fileURL.path),
      let modDate = attrs[.modificationDate] as? Date
    else {
      return false
    }
    return Date().timeIntervalSince(modDate) < cacheMaxAge
  }

  private func loadFromDiskCache(forYear year: Int) -> [String: HolidayEntry]? {
    let fileURL = cacheFileURL(forYear: year)
    guard FileManager.default.fileExists(atPath: fileURL.path),
      let data = try? Data(contentsOf: fileURL),
      let records = try? JSONDecoder().decode([CachedHolidayRecord].self, from: data)
    else {
      return nil
    }

    var dict: [String: HolidayEntry] = [:]
    for record in records {
      let kind: HolidayEntry.HolidayKind =
        record.kind == "workingAdjustmentDay" ? .workingAdjustmentDay : .statutoryHoliday
      dict[record.date] = HolidayEntry(date: record.date, name: record.name, kind: kind)
    }
    return dict.isEmpty ? nil : dict
  }

  private func saveToDiskCache(entries: [String: HolidayEntry], forYear year: Int) {
    let records = entries.values.map { entry in
      CachedHolidayRecord(date: entry.date, name: entry.name, kind: entry.kind.rawValue)
    }.sorted { $0.date < $1.date }

    guard let data = try? JSONEncoder().encode(records) else { return }
    let fileURL = cacheFileURL(forYear: year)
    try? data.write(to: fileURL, options: .atomic)
  }

  // MARK: - Bundled JSON Fallback

  private func loadFromBundle(forYear year: Int) -> [String: HolidayEntry] {
    let resourceName = "mainland-cn-\(year)"

    guard let url = Bundle.main.url(forResource: resourceName, withExtension: "json") else {
      return [:]
    }

    do {
      let data = try Data(contentsOf: url)
      let entries = try JSONDecoder().decode([BundledHolidayRecord].self, from: data)
      var dict: [String: HolidayEntry] = [:]
      for entry in entries {
        let kind: HolidayEntry.HolidayKind =
          entry.kind == "workingAdjustmentDay" ? .workingAdjustmentDay : .statutoryHoliday
        dict[entry.date] = HolidayEntry(date: entry.date, name: entry.name, kind: kind)
      }
      return dict
    } catch {
      NSLog("HolidayService: Failed to load \(resourceName).json: \(error)")
      return [:]
    }
  }
}

// MARK: - Codable Records

private struct CachedHolidayRecord: Codable {
  let date: String
  let name: String
  let kind: String
}

private struct BundledHolidayRecord: Decodable {
  let date: String
  let name: String
  let kind: String
}

private struct HolidayCNResponse: Decodable {
  let days: [HolidayCNDay]
}

private struct HolidayCNDay: Decodable {
  let name: String
  let date: String
  let isOffDay: Bool
}
