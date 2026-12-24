import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:cyber_cultivation/constants.dart';
import 'package:cyber_cultivation/services/game_data_service.dart';

void main() {
  group('GameDataService.getSaveDirectoryPath', () {
    Future<Directory> fakeAppSupportDir() async =>
        Directory('/Users/test/Library/Application Support/CyberCultivation');

    test(
      'honors debug save dir env var even when cwd is root / (LaunchServices)',
      () async {
        final path = await GameDataService.getSaveDirectoryPath(
          isDebug: true,
          environment: {
            AppConstants.debugSaveDirEnvVar: '/Users/test/Repos/repo',
          },
          currentDirectoryPath: '/',
          getAppSupportDir: fakeAppSupportDir,
        );

        expect(path, '/Users/test/Repos/repo');
      },
    );

    test(
      'uses cwd in debug mode when env var is unset and cwd is writable',
      () async {
        final path = await GameDataService.getSaveDirectoryPath(
          isDebug: true,
          environment: const {},
          currentDirectoryPath: '/Users/test/Repos/repo',
          getAppSupportDir: fakeAppSupportDir,
        );

        expect(path, '/Users/test/Repos/repo');
      },
    );

    test(
      'falls back to Application Support in debug mode when cwd is /',
      () async {
        final path = await GameDataService.getSaveDirectoryPath(
          isDebug: true,
          environment: const {},
          currentDirectoryPath: '/',
          getAppSupportDir: fakeAppSupportDir,
        );

        expect(
          path,
          '/Users/test/Library/Application Support/CyberCultivation',
        );
      },
    );

    test('always uses Application Support in release mode', () async {
      final path = await GameDataService.getSaveDirectoryPath(
        isDebug: false,
        environment: {
          AppConstants.debugSaveDirEnvVar: '/Users/test/Repos/repo',
        },
        currentDirectoryPath: '/Users/test/Repos/repo',
        getAppSupportDir: fakeAppSupportDir,
      );

      expect(path, '/Users/test/Library/Application Support/CyberCultivation');
    });
  });
}
