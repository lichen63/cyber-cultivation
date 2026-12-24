import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyber_cultivation/constants.dart';
import 'package:cyber_cultivation/l10n/app_localizations.dart';
import 'package:cyber_cultivation/widgets/accessibility_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(AppConstants.accessibilityChannel);

  group('AccessibilityDialog', () {
    late List<String> methodCalls;
    late bool requestResult;

    setUp(() {
      methodCalls = [];
      requestResult = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            methodCalls.add(call.method);
            switch (call.method) {
              case 'requestAccessibility':
                return requestResult;
              case 'checkAccessibility':
                return requestResult;
              case 'openAccessibilitySettings':
                return null;
              case 'revealAppInFinder':
                return null;
              default:
                return null;
            }
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    Widget createTestWidget({
      Locale locale = const Locale('en'),
      VoidCallback? onOpenSettings,
      VoidCallback? onPermissionGranted,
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
          body: AccessibilityDialog(
            themeColors: AppThemeColors.dark,
            onOpenSettings: onOpenSettings,
            onPermissionGranted: onPermissionGranted,
          ),
        ),
      );
    }

    testWidgets(
      'requests accessibility to register app before opening settings when not granted',
      (WidgetTester tester) async {
        var openSettingsCalled = false;
        await tester.pumpWidget(
          createTestWidget(onOpenSettings: () => openSettingsCalled = true),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Settings'));
        await tester.pump();

        expect(
          methodCalls,
          equals(['requestAccessibility', 'openAccessibilitySettings']),
        );
        expect(openSettingsCalled, isTrue);
      },
    );

    testWidgets(
      'closes dialog immediately without opening settings when request returns granted',
      (WidgetTester tester) async {
        requestResult = true;
        var grantedCalled = false;
        var openSettingsCalled = false;

        await tester.pumpWidget(
          createTestWidget(
            onOpenSettings: () => openSettingsCalled = true,
            onPermissionGranted: () => grantedCalled = true,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Settings'));
        await tester.pumpAndSettle();

        expect(methodCalls, equals(['requestAccessibility']));
        expect(grantedCalled, isTrue);
        expect(openSettingsCalled, isFalse);
      },
    );

    testWidgets('reveals app in Finder when Reveal App button is tapped', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reveal App'));
      await tester.pump();

      expect(methodCalls, equals(['revealAppInFinder']));
    });

    testWidgets('displays updated macOS instructions in English and Chinese', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestWidget(locale: const Locale('en')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('System & App Protection Override'),
        findsOneWidget,
      );

      await tester.pumpWidget(createTestWidget(locale: const Locale('zh')));
      await tester.pumpAndSettle();
      expect(find.textContaining('系统与应用保护覆盖'), findsOneWidget);
    });
  });
}
