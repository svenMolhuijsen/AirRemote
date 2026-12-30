import 'package:air_remote/features/remote/presentation/widgets/pointer_pad_hint.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_panel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

import '../../../helpers/helpers.dart';

void main() {
  late Mocks mocks;

  setUp(() => mocks = Mocks());

  Future<void> pumpAt(WidgetTester tester, double height) => tester.pumpScreen(
    mocks,
    Align(
      alignment: Alignment.topCenter,
      child: SizedBox(height: height, child: const PointerPanel()),
    ),
  );

  testWidgets('a tall pad shows the icon and the hint', (tester) async {
    await pumpAt(tester, 700);
    expect(find.byIcon(PhosphorIconsRegular.cursor), findsOneWidget);
    expect(find.textContaining('Tilt or drag'), findsOneWidget);
  });

  testWidgets('a short pad drops the hint but keeps the icon', (tester) async {
    await pumpAt(tester, 260);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Tilt or drag'), findsNothing);
    expect(find.byIcon(PhosphorIconsRegular.cursor), findsOneWidget);
  });

  testWidgets('a very short pad shows nothing, without overflow', (
    tester,
  ) async {
    // Only the pad itself is small here, as with both keyboards open.
    await tester.pumpScreen(
      mocks,
      const Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: 80,
          width: 300,
          child: PointerPadHint(
            selecting: false,
            gyroEnabled: true,
            gyroActive: false,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byIcon(PhosphorIconsRegular.cursor), findsNothing);
  });
}
