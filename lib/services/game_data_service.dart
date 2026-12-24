import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../constants.dart';
import '../models/game_data.dart';

class GameDataService {
  static const String _fileName = 'game_save.json';

  /// Resolves the directory path used for storing `game_save.json`.
  ///
  /// In debug mode:
  /// 1. Honors [AppConstants.debugSaveDirEnvVar] when set (e.g. LaunchServices).
  /// 2. Uses `Directory.current.path` unless it is the read-only root `/`.
  /// 3. Falls back to Application Support when launched from `/`.
  ///
  /// In release mode, always uses Application Support.
  static Future<String> getSaveDirectoryPath({
    bool isDebug = kDebugMode,
    Map<String, String>? environment,
    String? currentDirectoryPath,
    Future<Directory> Function()? getAppSupportDir,
  }) async {
    if (isDebug) {
      final env = environment ?? Platform.environment;
      final overrideDir = env[AppConstants.debugSaveDirEnvVar]?.trim();
      if (overrideDir != null && overrideDir.isNotEmpty) {
        return overrideDir;
      }
      final currentDir = currentDirectoryPath ?? Directory.current.path;
      if (currentDir != '/') {
        return currentDir;
      }
    }
    final directory =
        await (getAppSupportDir ?? getApplicationSupportDirectory)();
    return directory.path;
  }

  Future<String> _getFilePath() async {
    final dirPath = await getSaveDirectoryPath();
    return p.join(dirPath, _fileName);
  }

  Future<void> saveGameData(GameData data) async {
    try {
      final file = File(await _getFilePath());
      final jsonString = jsonEncode(data.toJson());
      await file.writeAsString(jsonString);
    } catch (e) {
      debugPrint('Error saving game data: $e');
    }
  }

  Future<String> generateUserId() async {
    final deviceInfo = DeviceInfoPlugin();
    String deviceIdentifier = 'unknown';

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceIdentifier =
            '${androidInfo.brand}:${androidInfo.device}:${androidInfo.id}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceIdentifier = '${iosInfo.name}:${iosInfo.identifierForVendor}';
      } else if (Platform.isLinux) {
        final linuxInfo = await deviceInfo.linuxInfo;
        deviceIdentifier = linuxInfo.machineId ?? 'unknown';
      } else if (Platform.isMacOS) {
        final macOsInfo = await deviceInfo.macOsInfo;
        deviceIdentifier = macOsInfo.systemGUID ?? 'unknown';
      } else if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        deviceIdentifier = windowsInfo.deviceId;
      }
    } catch (e) {
      debugPrint('Error getting device info: $e');
      deviceIdentifier = DateTime.now().toIso8601String(); // Fallback
    }

    var bytes = utf8.encode(deviceIdentifier);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<GameData?> loadGameData() async {
    try {
      final path = await _getFilePath();
      final file = File(path);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonMap = jsonDecode(jsonString);
        return GameData.fromJson(jsonMap);
      }
    } catch (e) {
      debugPrint('Error loading game data: $e');
      // Backup corrupted file and start fresh
      await _backupCorruptedFile();
    }
    return null;
  }

  /// Backs up a corrupted save file with timestamp
  Future<void> _backupCorruptedFile() async {
    try {
      final path = await _getFilePath();
      final file = File(path);

      if (await file.exists()) {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final backupPath = '$path.corrupted.$timestamp';
        await file.rename(backupPath);
        debugPrint('Corrupted save file backed up to: $backupPath');
      }
    } catch (e) {
      debugPrint('Error backing up corrupted file: $e');
      // If backup fails, try to delete the corrupted file
      try {
        final path = await _getFilePath();
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
          debugPrint('Deleted corrupted save file');
        }
      } catch (deleteError) {
        debugPrint('Error deleting corrupted file: $deleteError');
      }
    }
  }
}
