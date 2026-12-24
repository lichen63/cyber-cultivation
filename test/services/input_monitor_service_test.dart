import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyber_cultivation/constants.dart';
import 'package:cyber_cultivation/services/input_monitor_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const keyChannel = MethodChannel(AppConstants.keyEventsChannel);
  const mouseChannel = MethodChannel(AppConstants.mouseEventsChannel);

  group('InputMonitorService restart', () {
    late int keyListenCount;
    late int keyCancelCount;
    late int mouseListenCount;
    late int mouseCancelCount;

    setUp(() {
      keyListenCount = 0;
      keyCancelCount = 0;
      mouseListenCount = 0;
      mouseCancelCount = 0;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(keyChannel, (call) async {
            if (call.method == 'listen') keyListenCount++;
            if (call.method == 'cancel') keyCancelCount++;
            return null;
          });

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mouseChannel, (call) async {
            if (call.method == 'listen') mouseListenCount++;
            if (call.method == 'cancel') mouseCancelCount++;
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(keyChannel, null);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mouseChannel, null);
    });

    test(
      're-subscribes keyboard and mouse event channels on restart',
      () async {
        final service = InputMonitorService();
        service.initialize();
        await Future<void>.delayed(Duration.zero);

        expect(keyListenCount, 1);
        expect(mouseListenCount, 1);

        service.restart();
        await Future<void>.delayed(Duration.zero);

        expect(keyCancelCount, 1);
        expect(mouseCancelCount, 1);
        expect(keyListenCount, 2);
        expect(mouseListenCount, 2);

        service.dispose();
      },
    );

    test('does nothing when restart is called after dispose', () async {
      final service = InputMonitorService();
      service.initialize();
      await Future<void>.delayed(Duration.zero);

      service.dispose();
      await Future<void>.delayed(Duration.zero);

      service.restart();
      await Future<void>.delayed(Duration.zero);

      expect(keyListenCount, 1);
      expect(mouseListenCount, 1);
    });
  });
}
