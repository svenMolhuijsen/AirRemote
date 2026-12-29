import 'package:air_remote/app/app.dart';
import 'package:air_remote/core/flavor.dart';
import 'package:air_remote/features/pairing/presentation/view/pairing_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  group('App', () {
    testWidgets('renders PairingPage with discovered hosts', (tester) async {
      final repository = MockPairingRepository();
      when(repository.scanForHosts).thenAnswer((_) => Stream.value([testHost]));

      await tester.pumpWidget(
        App(
          config: const AppConfig(flavor: Flavor.staging),
          pairingRepository: repository,
        ),
      );
      await tester.pump();

      expect(find.byType(PairingPage), findsOneWidget);
      expect(find.text('Test laptop'), findsOneWidget);
    });
  });
}
