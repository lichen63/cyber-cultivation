import CoreWLAN
import Foundation

/// Helper class to get system process information using shell commands
/// This is a native Swift replacement for the Dart system_process_helper.dart
/// to eliminate Dart↔Swift round-trips for menu bar popover data
class SystemProcessHelper {
    
    static let shared = SystemProcessHelper()

    private static let defaultCommandTimeout: TimeInterval = 5.0
    private static let nettopCommandTimeout: TimeInterval = 3.0
    private static let terminateGracePeriod: TimeInterval = 0.2
    private static let publicIpCacheTTL: TimeInterval = 60.0
    private static let publicIpRequestTimeout: TimeInterval = 3.0
    private static let publicIpEndpoint = "https://api.ipify.org"

    private let publicIpLock = NSLock()
    private var cachedPublicIp: String?
    private var cachedPublicIpAt: Date?

    private init() {}
    
    // MARK: - Process Data Types
    
    typealias ProcessInfo = [String: Any]
    typealias NetworkInfo = [String: String]
    
    // MARK: - CPU Processes
    
    /// Get top CPU consuming processes using the `ps` command
    func getTopCpuProcesses(limit: Int = 5) -> [ProcessInfo] {
        guard let output = runCommand("/bin/ps", arguments: ["-arcwwxo", "pid,pcpu,comm", "-r"]) else {
            return []
        }
        
        var processes: [ProcessInfo] = []
        let lines = output.components(separatedBy: "\n")
        
        // Skip header line
        for i in 1..<lines.count where processes.count < limit {
            let line = lines[i].trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            
            let parts = line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            if parts.count >= 3,
               let pid = Int(parts[0]),
               let cpu = Double(parts[1]) {
                let fullPath = parts[2...].joined(separator: " ")
                let name = extractProcessName(from: fullPath)
                processes.append([
                    "pid": pid,
                    "cpu": cpu,
                    "name": name
                ])
            }
        }
        
        return processes
    }
    
    // MARK: - RAM Processes
    
    /// Get top RAM consuming processes using the `ps` command
    /// Returns memory usage in bytes (rss - resident set size)
    func getTopRamProcesses(limit: Int = 5) -> [ProcessInfo] {
        guard let output = runCommand("/bin/ps", arguments: ["-arcwwxo", "pid,rss,comm", "-m"]) else {
            return []
        }
        
        var processes: [ProcessInfo] = []
        let lines = output.components(separatedBy: "\n")
        
        // Skip header line
        for i in 1..<lines.count where processes.count < limit {
            let line = lines[i].trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            
            let parts = line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            if parts.count >= 3,
               let pid = Int(parts[0]),
               let rssKb = Int(parts[1]) {
                let fullPath = parts[2...].joined(separator: " ")
                let name = extractProcessName(from: fullPath)
                // Store as bytes for consistent formatting
                processes.append([
                    "pid": pid,
                    "memory": safeMultiply(rssKb, 1024),
                    "name": name
                ])
            }
        }
        
        return processes
    }
    
    // MARK: - Disk Processes
    
    /// Get top disk I/O processes using lsof
    func getTopDiskProcesses(limit: Int = 5) -> [ProcessInfo] {
        // Use lsof to get processes with open files
        guard let output = runCommand("/bin/sh", arguments: [
            "-c",
            "lsof -n 2>/dev/null | awk '$5==\"REG\" {print $2, $1}' | sort | uniq -c | sort -rn | head -\(limit * 2)"
        ]) else {
            return getTopDiskProcessesFallback(limit: limit)
        }
        
        var pidToData: [Int: ProcessInfo] = [:]
        var seenPids = Set<Int>()
        
        let lines = output.components(separatedBy: "\n")
        for line in lines where pidToData.count < limit {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { continue }
            
            let parts = trimmed.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            if parts.count >= 3,
               let count = Int(parts[0]),
               let pid = Int(parts[1]),
               count > 0,
               !seenPids.contains(pid) {
                let truncatedName = parts[2]
                if truncatedName == "COMMAND" || truncatedName == "PID" { continue }
                
                seenPids.insert(pid)
                pidToData[pid] = [
                    "pid": pid,
                    "name": truncatedName,
                    "bytesRead": safeMultiply(count, 4096),  // Estimated read bytes
                    "bytesWritten": safeMultiply(count, 2048)  // Estimated write bytes
                ]
            }
        }
        
        // Get full process names
        if !pidToData.isEmpty {
            let pids = pidToData.keys.map { String($0) }.joined(separator: ",")
            if let psOutput = runCommand("/bin/ps", arguments: ["-o", "pid=,comm=", "-p", pids]) {
                for line in psOutput.components(separatedBy: "\n") {
                    let trimmed = line.trimmingCharacters(in: .whitespaces)
                    if trimmed.isEmpty { continue }
                    
                    if let match = trimmed.range(of: #"^\s*(\d+)\s+(.+)$"#, options: .regularExpression) {
                        let matchStr = String(trimmed[match])
                        let parts = matchStr.trimmingCharacters(in: .whitespaces).components(separatedBy: .whitespaces).filter { !$0.isEmpty }
                        if parts.count >= 2,
                           let pid = Int(parts[0]) {
                            let fullName = extractProcessName(from: parts[1...].joined(separator: " "))
                            if pidToData[pid] != nil && !fullName.isEmpty {
                                pidToData[pid]?["name"] = fullName
                            }
                        }
                    }
                }
            }
        }
        
        if pidToData.isEmpty {
            return getTopDiskProcessesFallback(limit: limit)
        }
        
        return Array(pidToData.values)
    }
    
    private func getTopDiskProcessesFallback(limit: Int) -> [ProcessInfo] {
        guard let output = runCommand("/bin/ps", arguments: ["-arcwwxo", "pid,rss,comm", "-m"]) else {
            return []
        }
        
        var processes: [ProcessInfo] = []
        let lines = output.components(separatedBy: "\n")
        
        for i in 1..<lines.count where processes.count < limit {
            let line = lines[i].trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            
            let parts = line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            if parts.count >= 3,
               let pid = Int(parts[0]),
               let rss = Int(parts[1]),
               rss > 10000 {  // Only show processes with >10MB memory
                let fullPath = parts[2...].joined(separator: " ")
                let name = extractProcessName(from: fullPath)
                processes.append([
                    "pid": pid,
                    "name": name,
                    "bytesRead": safeMultiply(rss, 10),
                    "bytesWritten": safeMultiply(rss, 5)
                ])
            }
        }
        
        return processes
    }
    
    // MARK: - Network Processes
    
    /// Get top network consuming processes using nettop
    func getTopNetworkProcesses(limit: Int = 5) -> [ProcessInfo] {
        // `-n` disables reverse DNS resolution so nettop never blocks on slow/VPN DNS
        guard let output = runCommand(
            "/usr/bin/nettop",
            arguments: ["-P", "-L", "1", "-n", "-J", "bytes_in,bytes_out"],
            timeout: Self.nettopCommandTimeout
        ) else {
            return []
        }
        
        var pidToData: [Int: ProcessInfo] = [:]
        let lines = output.components(separatedBy: "\n")
        
        // nettop output: process_name.pid, bytes_in, bytes_out
        for i in 1..<lines.count {
            let line = lines[i].trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            
            let parts = line.components(separatedBy: ",")
            if parts.count >= 3 {
                let processInfo = parts[0].trimmingCharacters(in: .whitespaces)
                let bytesIn = Int(parts[1].trimmingCharacters(in: .whitespaces)) ?? 0
                let bytesOut = Int(parts[2].trimmingCharacters(in: .whitespaces)) ?? 0
                let totalBytes = safeAdd(bytesIn, bytesOut)
                
                if totalBytes > 0 {
                    // Extract process name and pid (format: name.pid)
                    if let dotIndex = processInfo.lastIndex(of: ".") {
                        let truncatedName = String(processInfo[..<dotIndex])
                        let pidStr = String(processInfo[processInfo.index(after: dotIndex)...])
                        if let pid = Int(pidStr), pid > 0 {
                            pidToData[pid] = [
                                "pid": pid,
                                "name": truncatedName,
                                "download": bytesIn,
                                "upload": bytesOut
                            ]
                        }
                    }
                }
            }
        }
        
        // Get full process names
        if !pidToData.isEmpty {
            let pids = pidToData.keys.map { String($0) }.joined(separator: ",")
            if let psOutput = runCommand("/bin/ps", arguments: ["-o", "pid=,comm=", "-p", pids]) {
                for line in psOutput.components(separatedBy: "\n") {
                    let trimmed = line.trimmingCharacters(in: .whitespaces)
                    if trimmed.isEmpty { continue }
                    
                    let parts = trimmed.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
                    if parts.count >= 2,
                       let pid = Int(parts[0]) {
                        let fullName = extractProcessName(from: parts[1...].joined(separator: " "))
                        if pidToData[pid] != nil && !fullName.isEmpty {
                            pidToData[pid]?["name"] = fullName
                        }
                    }
                }
            }
        }
        
        // Sort by total bytes and return top results
        let sorted = pidToData.values.sorted { a, b in
            let totalA = safeAdd(a["download"] as? Int ?? 0, a["upload"] as? Int ?? 0)
            let totalB = safeAdd(b["download"] as? Int ?? 0, b["upload"] as? Int ?? 0)
            return totalA > totalB
        }
        
        return Array(sorted.prefix(limit))
    }
    
    // MARK: - GPU Processes
    
    /// Get GPU-intensive processes (approximated via CPU usage)
    func getTopGpuProcesses(limit: Int = 5) -> [ProcessInfo] {
        guard let output = runCommand("/bin/ps", arguments: ["-arcwwxo", "pid,pcpu,comm", "-r"]) else {
            return []
        }
        
        let gpuApps = [
            "WindowServer", "Safari", "Chrome", "Firefox", "Brave", "Arc",
            "Unity", "Unreal", "Blender", "Final Cut", "Motion", "Compressor",
            "DaVinci", "Premiere", "After Effects", "Photoshop", "Illustrator",
            "Sketch", "Figma", "Steam", "Parallels", "VMware", "VirtualBox",
            "qemu", "CyberCultivation"
        ]
        
        var processes: [ProcessInfo] = []
        let lines = output.components(separatedBy: "\n")
        
        for i in 1..<lines.count {
            let line = lines[i].trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            
            let parts = line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            if parts.count >= 3,
               let pid = Int(parts[0]),
               let cpu = Double(parts[1]) {
                let fullPath = parts[2...].joined(separator: " ")
                let name = extractProcessName(from: fullPath)
                
                // Include if it's a known GPU app or has significant CPU usage
                let isGpuApp = gpuApps.contains { name.lowercased().contains($0.lowercased()) }
                if isGpuApp || cpu > 1.0 {
                    processes.append([
                        "pid": pid,
                        "gpu": cpu,
                        "name": name
                    ])
                    if processes.count >= limit { break }
                }
            }
        }
        
        return processes
    }
    
    // MARK: - Battery/Energy Processes
    
    /// Get top energy consuming processes using top command
    func getTopBatteryProcesses(limit: Int = 5) -> [ProcessInfo] {
        guard let output = runCommand("/bin/sh", arguments: [
            "-c",
            "top -l 2 -n \(limit + 5) -stats pid,cpu,command -o cpu | tail -\(limit + 3)"
        ]) else {
            return getTopBatteryProcessesFallback(limit: limit)
        }
        
        var processes: [ProcessInfo] = []
        let lines = output.components(separatedBy: "\n")
        
        for line in lines where processes.count < limit {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { continue }
            
            let parts = trimmed.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            if parts.count >= 3,
               let pid = Int(parts[0]),
               let cpu = Double(parts[1]),
               cpu > 0 {
                let name = extractProcessName(from: parts[2...].joined(separator: " "))
                processes.append([
                    "pid": pid,
                    "energy": cpu,
                    "name": name
                ])
            }
        }
        
        if processes.isEmpty {
            return getTopBatteryProcessesFallback(limit: limit)
        }
        
        return processes
    }
    
    private func getTopBatteryProcessesFallback(limit: Int) -> [ProcessInfo] {
        guard let output = runCommand("/bin/ps", arguments: ["-arcwwxo", "pid,pcpu,comm", "-r"]) else {
            return []
        }
        
        var processes: [ProcessInfo] = []
        let lines = output.components(separatedBy: "\n")
        
        for i in 1..<lines.count where processes.count < limit {
            let line = lines[i].trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            
            let parts = line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            if parts.count >= 3,
               let pid = Int(parts[0]),
               let cpu = Double(parts[1]),
               cpu > 0 {
                let fullPath = parts[2...].joined(separator: " ")
                let name = extractProcessName(from: fullPath)
                processes.append([
                    "pid": pid,
                    "energy": cpu,
                    "name": name
                ])
            }
        }
        
        return processes
    }
    
    // MARK: - Network Info
    
    /// Get fast local network interface information (without blocking on external public IP lookup).
    /// Pre-fills `publicIp` from the short-lived cache if available.
    func getLocalNetworkInfo() -> NetworkInfo {
        var info: NetworkInfo = [
            "interfaceType": "-",
            "networkName": "-",
            "localIp": "-",
            "publicIp": getCachedPublicIp() ?? "-",
            "macAddress": "-",
            "gateway": "-"
        ]
        
        // Get the primary network interface using route
        var activeInterface: String?
        var isVpnActive = false
        
        if let routeOutput = runCommand("/sbin/route", arguments: ["-n", "get", "default"]) {
            // Parse interface name
            if let interfaceMatch = routeOutput.range(of: #"interface:\s*(\S+)"#, options: .regularExpression) {
                let matchStr = String(routeOutput[interfaceMatch])
                let parts = matchStr.components(separatedBy: ":").map { $0.trimmingCharacters(in: .whitespaces) }
                if parts.count >= 2 {
                    activeInterface = parts[1]
                }
            }
            // Parse gateway
            if let gatewayMatch = routeOutput.range(of: #"gateway:\s*(\S+)"#, options: .regularExpression) {
                let matchStr = String(routeOutput[gatewayMatch])
                let parts = matchStr.components(separatedBy: ":").map { $0.trimmingCharacters(in: .whitespaces) }
                if parts.count >= 2 {
                    info["gateway"] = parts[1]
                }
            }
        }
        
        // Check if VPN interface and find physical interface
        if let iface = activeInterface, isVpnInterface(iface) {
            isVpnActive = true
            if let physicalInterface = findPhysicalInterface() {
                activeInterface = physicalInterface
                info["gateway"] = "-"
            }
        }
        
        // Get local IP and MAC address using ifconfig
        if let iface = activeInterface {
            if let ifconfigOutput = runCommand("/sbin/ifconfig", arguments: [iface]) {
                // Extract IPv4 address
                if let inetMatch = ifconfigOutput.range(of: #"inet\s+(\d+\.\d+\.\d+\.\d+)"#, options: .regularExpression) {
                    let matchStr = String(ifconfigOutput[inetMatch])
                    let parts = matchStr.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
                    if parts.count >= 2 {
                        info["localIp"] = parts[1]
                    }
                }
                
                // Extract MAC address
                if let etherMatch = ifconfigOutput.range(of: #"(?:ether|lladdr)\s+([0-9a-fA-F:]+)"#, options: .regularExpression) {
                    let matchStr = String(ifconfigOutput[etherMatch])
                    let parts = matchStr.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
                    if parts.count >= 2 {
                        info["macAddress"] = parts[1].uppercased()
                    }
                }
            }
            
            // Get gateway for physical interface when VPN is active
            if isVpnActive {
                if let gateway = getGatewayForInterface(iface) {
                    info["gateway"] = gateway
                }
            }
            
            // Determine interface type and get Wi-Fi SSID quickly without calling slow system_profiler
            var isWifi = false
            if iface.hasPrefix("en") {
                if let wifiInterface = CWWiFiClient.shared().interface(withName: iface) {
                    isWifi = true
                    info["interfaceType"] = "WiFi"
                    if let ssid = wifiInterface.ssid(), !ssid.isEmpty, ssid != "<redacted>" {
                        info["networkName"] = ssid
                    } else if let fallbackSsid = getWifiSsidViaNetworkSetup(iface) {
                        info["networkName"] = fallbackSsid
                    } else {
                        info["networkName"] = "Connected"
                    }
                } else if let fallbackSsid = getWifiSsidViaNetworkSetup(iface) {
                    isWifi = true
                    info["interfaceType"] = "WiFi"
                    info["networkName"] = fallbackSsid
                }
            }
            
            // If not WiFi, treat as Ethernet/VM network
            if !isWifi {
                if iface.hasPrefix("en") {
                    info["interfaceType"] = "Ethernet"
                } else if iface.hasPrefix("bridge") {
                    info["interfaceType"] = "Bridge"
                } else if iface.hasPrefix("vmnet") {
                    info["interfaceType"] = "VMware"
                } else if iface.hasPrefix("vnic") {
                    info["interfaceType"] = "Virtual"
                } else {
                    info["interfaceType"] = iface
                }
                info["networkName"] = iface
            }
        }
        
        return info
    }

    /// Get complete network interface information including public IP
    func getNetworkInfo() -> NetworkInfo {
        var info = getLocalNetworkInfo()
        if info["publicIp"] == "-", let publicIp = getPublicIp() {
            info["publicIp"] = publicIp
        }
        return info
    }

    /// Returns a fresh cached public IP if within TTL.
    func getCachedPublicIp() -> String? {
        publicIpLock.lock()
        defer { publicIpLock.unlock() }
        guard let ip = cachedPublicIp,
              let fetchedAt = cachedPublicIpAt,
              Date().timeIntervalSince(fetchedAt) < Self.publicIpCacheTTL else {
            return nil
        }
        return ip
    }

    /// Fetches the public IP address with a bounded timeout and short-lived cache.
    func getPublicIp() -> String? {
        if let cached = getCachedPublicIp() {
            return cached
        }
        guard let url = URL(string: Self.publicIpEndpoint) else {
            return nil
        }

        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = Self.publicIpRequestTimeout
        config.timeoutIntervalForResource = Self.publicIpRequestTimeout
        let session = URLSession(configuration: config)
        defer { session.invalidateAndCancel() }

        let semaphore = DispatchSemaphore(value: 0)
        let resultLock = NSLock()
        var fetchedIp: String?

        let task = session.dataTask(with: url) { data, response, _ in
            defer { semaphore.signal() }
            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode),
                  let data = data,
                  let text = String(data: data, encoding: .utf8) else {
                return
            }
            let candidate = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if candidate.range(of: #"^\d{1,3}(\.\d{1,3}){3}$"#, options: .regularExpression) != nil {
                resultLock.lock()
                fetchedIp = candidate
                resultLock.unlock()
            }
        }
        task.resume()
        let waitResult = semaphore.wait(timeout: .now() + Self.publicIpRequestTimeout + 0.5)
        if waitResult == .timedOut {
            task.cancel()
            return nil
        }

        resultLock.lock()
        let resolvedIp = fetchedIp
        resultLock.unlock()

        if let ip = resolvedIp {
            publicIpLock.lock()
            cachedPublicIp = ip
            cachedPublicIpAt = Date()
            publicIpLock.unlock()
        }
        return resolvedIp
    }

    private func getWifiSsidViaNetworkSetup(_ iface: String) -> String? {
        guard let wifiOutput = runCommand("/usr/sbin/networksetup", arguments: ["-getairportnetwork", iface]) else {
            return nil
        }
        guard wifiOutput.contains("Current Wi-Fi Network:") || wifiOutput.contains("Current Airport Network:") else {
            return nil
        }
        let parts = wifiOutput.components(separatedBy: ":")
        guard parts.count >= 2 else { return nil }
        let ssid = parts[1...].joined(separator: ":").trimmingCharacters(in: .whitespacesAndNewlines)
        if ssid.isEmpty || ssid == "<redacted>" {
            return nil
        }
        return ssid
    }
    
    // MARK: - Helper Methods
    
    private func isVpnInterface(_ interfaceName: String) -> Bool {
        let vpnPrefixes = ["utun", "ipsec", "ppp", "tun", "tap", "gif", "stf"]
        let lowerName = interfaceName.lowercased()
        return vpnPrefixes.contains { lowerName.hasPrefix($0) }
    }
    
    private func findPhysicalInterface() -> String? {
        guard let output = runCommand("/usr/sbin/networksetup", arguments: ["-listnetworkserviceorder"]) else {
            return nil
        }
        
        // Parse interface names from output
        let pattern = #"\(Hardware Port:\s*[^,]+,\s*Device:\s*(\w+)\)"#
        let regex = try? NSRegularExpression(pattern: pattern, options: [])
        let matches = regex?.matches(in: output, options: [], range: NSRange(output.startIndex..., in: output)) ?? []
        
        for match in matches {
            if let deviceRange = Range(match.range(at: 1), in: output) {
                let device = String(output[deviceRange]).trimmingCharacters(in: .whitespaces)
                
                if device.isEmpty || isVpnInterface(device) { continue }
                
                if device.hasPrefix("en") {
                    if let ifconfigOutput = runCommand("/sbin/ifconfig", arguments: [device]) {
                        if ifconfigOutput.contains("inet ") && ifconfigOutput.contains("status: active") {
                            return device
                        }
                    }
                }
            }
        }
        
        // Fallback: scan en0-en9
        for i in 0...9 {
            let device = "en\(i)"
            if let ifconfigOutput = runCommand("/sbin/ifconfig", arguments: [device]) {
                if ifconfigOutput.contains("inet ") && ifconfigOutput.contains("status: active") {
                    return device
                }
            }
        }
        
        return nil
    }
    
    private func getGatewayForInterface(_ interfaceName: String) -> String? {
        guard let output = runCommand("/usr/sbin/networksetup", arguments: ["-listnetworkserviceorder"]) else {
            return nil
        }
        
        // Find service name for this interface
        let pattern = #"\((\d+)\)\s+([^\n]+)\n\(Hardware Port:[^,]+,\s*Device:\s*"# + NSRegularExpression.escapedPattern(for: interfaceName) + #"\)"#
        if let regex = try? NSRegularExpression(pattern: pattern, options: []),
           let match = regex.firstMatch(in: output, options: [], range: NSRange(output.startIndex..., in: output)),
           let serviceNameRange = Range(match.range(at: 2), in: output) {
            let serviceName = String(output[serviceNameRange]).trimmingCharacters(in: .whitespaces)
            
            // Get network info for this service
            if let infoOutput = runCommand("/usr/sbin/networksetup", arguments: ["-getinfo", serviceName]) {
                if let routerMatch = infoOutput.range(of: #"Router:\s*(\d+\.\d+\.\d+\.\d+)"#, options: .regularExpression) {
                    let matchStr = String(infoOutput[routerMatch])
                    let parts = matchStr.components(separatedBy: ":").map { $0.trimmingCharacters(in: .whitespaces) }
                    if parts.count >= 2 {
                        return parts[1]
                    }
                }
            }
        }
        
        return nil
    }
    
    private func extractProcessName(from path: String) -> String {
        if path.contains("/") {
            return path.components(separatedBy: "/").last ?? path
        }
        return path
    }
    
    private func safeAdd(_ lhs: Int, _ rhs: Int) -> Int {
        let (result, overflow) = lhs.addingReportingOverflow(rhs)
        if overflow {
            return (lhs >= 0 && rhs >= 0) ? Int.max : Int.min
        }
        return result
    }

    private func safeMultiply(_ lhs: Int, _ rhs: Int) -> Int {
        let (result, overflow) = lhs.multipliedReportingOverflow(by: rhs)
        if overflow {
            return (lhs >= 0) == (rhs >= 0) ? Int.max : Int.min
        }
        return result
    }

    private func runCommand(
        _ command: String,
        arguments: [String],
        timeout: TimeInterval = SystemProcessHelper.defaultCommandTimeout
    ) -> String? {
        let task = Process()
        let pipe = Pipe()

        task.standardInput = FileHandle.nullDevice
        task.standardOutput = pipe
        task.standardError = FileHandle.nullDevice
        task.executableURL = URL(fileURLWithPath: command)
        task.arguments = arguments

        do {
            try task.run()
        } catch {
            return nil
        }

        let readGroup = DispatchGroup()
        var outputData = Data()
        readGroup.enter()
        DispatchQueue.global(qos: .utility).async {
            // Drain stdout continuously to avoid pipe buffer deadlocks on large outputs
            outputData = pipe.fileHandleForReading.readDataToEndOfFile()
            readGroup.leave()
        }

        if readGroup.wait(timeout: .now() + timeout) == .timedOut {
            if task.isRunning {
                task.terminate()
                if readGroup.wait(timeout: .now() + Self.terminateGracePeriod) == .timedOut && task.isRunning {
                    let pid = task.processIdentifier
                    if pid > 0 {
                        kill(pid, SIGKILL)
                    }
                    _ = readGroup.wait(timeout: .now() + Self.terminateGracePeriod)
                }
            }
            if !task.isRunning {
                task.waitUntilExit()
            }
            return nil
        }

        task.waitUntilExit()
        return String(data: outputData, encoding: .utf8)
    }
}
