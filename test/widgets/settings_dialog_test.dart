import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:cyber_cultivation/constants.dart';
import 'package:cyber_cultivation/l10n/app_localizations.dart';
import 'package:cyber_cultivation/models/key_shield_config.dart';
import 'package:cyber_cultivation/models/menu_bar_settings.dart';
import 'package:cyber_cultivation/widgets/settings_dialog.dart';

void main() {
  group('SettingsDialog app version display', () {
    Widget createTestWidget({
      Locale locale = const Locale('en'),
      String? appVersion,
      VoidCallback? onResetLevelExp,
    }) {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('zh')],
        locale: locale,
        home: Scaffold(
          body: SettingsDialog(
            isAlwaysOnTop: false,
            isAntiSleepEnabled: false,
            isAlwaysShowActionButtons: false,
            isAutoStartEnabled: false,
            isShowSystemStats: true,
            isShowKeyboardTrack: true,
            isShowMouseTrack: true,
            systemStatsRefreshSeconds: 2,
            themeMode: AppThemeMode.dark,
            themeColors: AppThemeColors.dark,
            menuBarSettings: const MenuBarSettings(),
            keyShieldConfig: const KeyShieldConfig(),
            onAlwaysOnTopChanged: (_) {},
            onAntiSleepChanged: (_) {},
            onAlwaysShowActionButtonsChanged: (_) {},
            onAutoStartChanged: (_) {},
            onShowSystemStatsChanged: (_) {},
            onShowKeyboardTrackChanged: (_) {},
            onShowMouseTrackChanged: (_) {},
            onSystemStatsRefreshSecondsChanged: (_) {},
            onLanguageChanged: (_) {},
            onThemeModeChanged: (_) {},
            onMenuBarSettingsChanged: (_) {},
            onKeyShieldConfigChanged: (_) {},
            onResetLevelExp: onResetLevelExp,
            appVersion: appVersion,
          ),
        ),
      );
    }

    testWidgets('loads and displays app version from PackageInfo in English', (
      WidgetTester tester,
    ) async {
      PackageInfo.setMockInitialValues(
        appName: 'Cyber Cultivation',
        packageName: 'com.lichen63.cyber_cultivation',
        version: '0.0.24',
        buildNumber: '1',
        buildSignature: '',
      );

      await tester.pumpWidget(createTestWidget(onResetLevelExp: () {}));
      await tester.pumpAndSettle();

      final versionFinder = find.text('Version 0.0.24');
      expect(versionFinder, findsOneWidget);

      // Verify version appears below the reset button at the bottom of content
      final resetFinder = find.text('Reset Level & EXP');
      expect(resetFinder, findsOneWidget);
      expect(
        tester.getTopLeft(versionFinder).dy,
        greaterThan(tester.getBottomLeft(resetFinder).dy),
      );
    });

    testWidgets('displays localized version label in Chinese', (
      WidgetTester tester,
    ) async {
      PackageInfo.setMockInitialValues(
        appName: 'Cyber Cultivation',
        packageName: 'com.lichen63.cyber_cultivation',
        version: '1.2.3',
        buildNumber: '4',
        buildSignature: '',
      );

      await tester.pumpWidget(createTestWidget(locale: const Locale('zh')));
      await tester.pumpAndSettle();

      expect(find.text('版本 1.2.3'), findsOneWidget);
    });

    testWidgets('uses provided appVersion directly when supplied', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestWidget(appVersion: '2.0.0'));
      await tester.pump();

      expect(find.text('Version 2.0.0'), findsOneWidget);
    });

    testWidgets('omits version text when version is empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestWidget(appVersion: ''));
      await tester.pumpAndSettle();

      expect(find.textContaining('Version'), findsNothing);
    });
  });
}
