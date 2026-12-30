import 'package:air_remote/features/remote/presentation/cubit/seek_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/seek_banner.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../../helpers/helpers.dart';

void main() {
  late Mocks mocks;

  setUp(() => mocks = Mocks());

  testWidgets('nothing shows while no seek key is held', (tester) async {
    await tester.pumpScreen(mocks, const SeekBanner());
    expect(find.byType(UnaCard), findsNothing);
  });

  testWidgets('holding asks to keep holding, with a filling bar', (
    tester,
  ) async {
    when(() => mocks.seek.state)
        .thenReturn(const SeekState(direction: SeekDirection.forward));
    await tester.pumpScreen(mocks, const SeekBanner());
    expect(find.text('Hold for 3 seconds for the next one'), findsOneWidget);

    double bar() =>
        tester.widget<UnaProgressBar>(find.byType(UnaProgressBar)).value!;
    final start = bar();
    await tester.pump(const Duration(milliseconds: 1500));
    expect(bar(), greaterThan(start));
  });

  testWidgets('back asks for the previous one', (tester) async {
    when(() => mocks.seek.state)
        .thenReturn(const SeekState(direction: SeekDirection.back));
    await tester.pumpScreen(mocks, const SeekBanner());
    expect(
      find.text('Hold for 3 seconds for the previous one'),
      findsOneWidget,
    );
  });

  testWidgets('a skip says where it went', (tester) async {
    whenListen(
      mocks.seek,
      Stream.fromIterable(const [
        SeekState(direction: SeekDirection.back, skipped: true),
      ]),
      initialState: const SeekState(direction: SeekDirection.back),
    );
    await tester.pumpScreen(mocks, const SeekBanner());
    await tester.pump();
    expect(find.text('Previous'), findsOneWidget);
    expect(find.byType(UnaProgressBar), findsNothing);
  });

  testWidgets('a forward skip says next', (tester) async {
    when(() => mocks.seek.state).thenReturn(
      const SeekState(direction: SeekDirection.forward, skipped: true),
    );
    await tester.pumpScreen(mocks, const SeekBanner());
    expect(find.text('Next'), findsOneWidget);
  });
}
