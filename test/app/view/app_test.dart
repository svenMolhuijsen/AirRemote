import 'package:air_remote/app/app.dart';
import 'package:air_remote/core/flavor.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../helpers/helpers.dart';

void main() {
  group('App', () {
    testWidgets('development flavor runs on the fake Bluetooth', (
      tester,
    ) async {
      await tester.pumpWidget(
        const App(
          liquidGlass: LiquidGlassMode.auto,
          config: AppConfig(flavor: Flavor.development),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Work laptop'), findsOneWidget);
    });

    testWidgets('staging flavor scans through the HID channel', (tester) async {
      final channel = MockHidChannel();
      when(channel.prepare).thenAnswer((_) async {});
      when(channel.scan).thenAnswer(
        (_) => Stream.value([
          {'address': 'AA', 'name': 'Real laptop'},
        ]),
      );
      await tester.pumpWidget(
        App(
          liquidGlass: LiquidGlassMode.auto,
          config: const AppConfig(flavor: Flavor.staging),
          hidChannel: channel,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Real laptop'), findsOneWidget);
    });

    testWidgets('pairs with a laptop and opens the remote', (tester) async {
      final pairing = MockPairingRepository();
      when(pairing.scanForHosts).thenAnswer((_) => Stream.value([testHost]));
      when(() => pairing.requestPairing(testHost))
          .thenAnswer((_) async => '123456');
      when(pairing.confirmPairing).thenAnswer((_) async {});
      when(pairing.pairedHosts).thenAnswer((_) async => [testHost]);
      // The mouse starts the gyro as soon as the remote opens.
      final motion = MockMotionRepository();
      when(motion.gyroscope).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(
        App(
          liquidGlass: LiquidGlassMode.auto,
          config: const AppConfig(flavor: Flavor.staging),
          pairingRepository: pairing,
          remoteInputRepository: MockRemoteInputRepository(),
          motionRepository: motion,
        ),
      );
      await tester.pump();
      expect(find.text('Test laptop'), findsOneWidget);

      // Each step slides in as a carousel; let it settle before tapping.
      const slide = Duration(milliseconds: 400);
      await tester.tap(find.text('Connect'));
      await tester.pump();
      await tester.pump(slide);
      expect(find.text('123 456'), findsOneWidget);

      await tester.tap(find.text('It matches'));
      await tester.pump();
      await tester.pump(slide);
      expect(find.byType(RemotePage), findsOneWidget);

      // Opening each mode creates its cubit.
      await tester.tap(find.text('Gamepad'));
      await tester.pump();
      await tester.pump(slide);
      expect(find.text('LB'), findsOneWidget);
      await tester.tap(find.text('Keyboard'));
      await tester.pump();
      await tester.pump(slide);
      expect(find.text('Esc'), findsOneWidget);
    });
  });
}
