import 'dart:async';
import 'dart:io';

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
    late bool checkResult;
    Completer<bool>? pendingCheckCompleter;
    Completer<bool>? pendingRequestCompleter;

    setUp(() {
      methodCalls = [];
      requestResult = false;
      checkResult = false;
      pendingCheckCompleter = null;
      pendingRequestCompleter = null;
      AccessibilityService.isMacOS = () => true;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            methodCalls.add(call.method);
            switch (call.method) {
              case 'requestAccessibility':
                if (pendingRequestCompleter != null) {
                  return pendingRequestCompleter!.future;
                }
                return requestResult;
              case 'checkAccessibility':
                if (pendingCheckCompleter != null) {
                  return pendingCheckCompleter!.future;
                }
                return checkResult;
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
      AccessibilityService.isMacOS = () => Platform.isMacOS;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    Future<void> pumpDialogOnSeparateRoute(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
      VoidCallback? onOpenSettings,
      VoidCallback? onPermissionGranted,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(locale),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('zh')],
          locale: locale,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => AccessibilityDialog.show(
                    context: context,
                    themeColors: AppThemeColors.dark,
                    onOpenSettings: onOpenSettings,
                    onPermissionGranted: onPermissionGranted,
                  ),
                  child: const Text('Home'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'requests accessibility to register app before opening settings when not granted',
      (WidgetTester tester) async {
        var openSettingsCalled = false;
        await pumpDialogOnSeparateRoute(
          tester,
          onOpenSettings: () => openSettingsCalled = true,
        );

        await tester.tap(find.text('Open Settings'));
        await tester.pump();

        expect(
          methodCalls,
          equals(['requestAccessibility', 'openAccessibilitySettings']),
        );
        expect(openSettingsCalled, isTrue);
        expect(find.byType(AccessibilityDialog), findsOneWidget);
      },
    );

    testWidgets(
      'dismisses dialog route and keeps home route when request returns granted',
      (WidgetTester tester) async {
        requestResult = true;
        var grantedCount = 0;
        var openSettingsCalled = false;

        await pumpDialogOnSeparateRoute(
          tester,
          onOpenSettings: () => openSettingsCalled = true,
          onPermissionGranted: () => grantedCount++,
        );

        await tester.tap(find.text('Open Settings'));
        await tester.pumpAndSettle();

        expect(methodCalls, equals(['requestAccessibility']));
        expect(grantedCount, 1);
        expect(openSettingsCalled, isFalse);
        expect(find.byType(AccessibilityDialog), findsNothing);
        expect(find.text('Home'), findsOneWidget);
      },
    );

    testWidgets(
      'completes only once when polling check and Open Settings request both return true',
      (WidgetTester tester) async {
        var grantedCount = 0;
        await pumpDialogOnSeparateRoute(
          tester,
          onPermissionGranted: () => grantedCount++,
        );

        // First tap starts polling (request returns false).
        await tester.tap(find.text('Open Settings'));
        await tester.pump();

        // Next poll and second Open Settings tap overlap in flight.
        pendingCheckCompleter = Completer<bool>();
        pendingRequestCompleter = Completer<bool>();

        // Trigger one periodic poll tick (1 second).
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.text('Open Settings'));
        await tester.pump();

        pendingCheckCompleter!.complete(true);
        pendingRequestCompleter!.complete(true);
        await tester.pumpAndSettle();

        expect(grantedCount, 1);
        expect(find.byType(AccessibilityDialog), findsNothing);
        expect(find.text('Home'), findsOneWidget);
      },
    );

    testWidgets('reveals app in Finder when Reveal App button is tapped', (
      WidgetTester tester,
    ) async {
      await pumpDialogOnSeparateRoute(tester);

      await tester.tap(find.text('Reveal App'));
      await tester.pump();

      expect(methodCalls, equals(['revealAppInFinder']));
    });

    testWidgets('displays updated macOS instructions in English and Chinese', (
      WidgetTester tester,
    ) async {
      await pumpDialogOnSeparateRoute(tester, locale: const Locale('en'));
      expect(
        find.textContaining('System & App Protection Override'),
        findsOneWidget,
      );

      await pumpDialogOnSeparateRoute(tester, locale: const Locale('zh'));
      expect(find.textContaining('系统与应用保护覆盖'), findsOneWidget);
    });
  });
}
