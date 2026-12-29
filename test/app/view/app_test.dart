import 'package:air_remote/app/app.dart';
import 'package:air_remote/core/flavor.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../helpers/helpers.dart';

void main() {
  group('App', () {
    testWidgets('pairs with a laptop and opens the remote', (tester) async {
      final pairing = MockPairingRepository();
      when(pairing.scanForHosts).thenAnswer((_) => Stream.value([testHost]));
      when(() => pairing.requestPairing(testHost))
          .thenAnswer((_) async => '123456');
      when(pairing.confirmPairing).thenAnswer((_) async {});
      when(pairing.pairedHosts).thenAnswer((_) async => [testHost]);

      await tester.pumpWidget(
        App(
          config: const AppConfig(flavor: Flavor.staging),
          pairingRepository: pairing,
          remoteInputRepository: MockRemoteInputRepository(),
          motionRepository: MockMotionRepository(),
        ),
      );
      await tester.pump();
      expect(find.text('Test laptop'), findsOneWidget);

      await tester.tap(find.text('Connect'));
      await tester.pump();
      await tester.pump();
      expect(find.text('123 456'), findsOneWidget);

      await tester.tap(find.text('It matches'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(RemotePage), findsOneWidget);

      // Opening each mode creates its cubit.
      await tester.tap(find.byIcon(PhosphorIconsRegular.gameController));
      await tester.pump();
      expect(find.text('L1'), findsOneWidget);
      await tester.tap(find.byIcon(PhosphorIconsRegular.keyboard));
      await tester.pump();
      expect(find.text('Esc'), findsOneWidget);
    });
  });
}
