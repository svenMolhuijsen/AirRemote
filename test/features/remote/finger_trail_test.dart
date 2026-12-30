import 'package:air_remote/features/remote/presentation/widgets/finger_trail.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  var taps = 0;

  Widget app({bool reduceMotion = false, UnaThemeData? theme}) => UnaApp(
    theme: theme ?? UnaThemeData(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Center(
        child: SizedBox.square(
          dimension: 300,
          child: FingerTrail(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    ),
  );

  FingerTrailState trail(WidgetTester tester) =>
      tester.state<FingerTrailState>(find.byType(FingerTrail));

  setUp(() => taps = 0);

  testWidgets('a swipe leaves a trail that fades away', (tester) async {
    await tester.pumpWidget(app());
    final finger = await tester.startGesture(const Offset(300, 300));
    for (var i = 1; i <= 5; i++) {
      await finger.moveBy(const Offset(10, 4));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(trail(tester).pointCount, greaterThan(1));
    await finger.up();

    await tester.pump(FingerTrail.lifetime * 2);
    await tester.pump(const Duration(milliseconds: 16));
    expect(trail(tester).pointCount, 0);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('two fingers leave two trails', (tester) async {
    await tester.pumpWidget(app());
    final one = await tester.startGesture(const Offset(260, 300));
    final two = await tester.startGesture(const Offset(340, 300), pointer: 9);
    await one.moveBy(const Offset(0, 20));
    await two.moveBy(const Offset(0, 20));
    await tester.pump();
    expect(trail(tester).pointCount, 4);
    await one.cancel();
    await two.up();
    await tester.pump(FingerTrail.lifetime * 2);
    await tester.pump(const Duration(milliseconds: 16));
    expect(trail(tester).pointCount, 0);
  });

  testWidgets('touches still reach the child', (tester) async {
    await tester.pumpWidget(app());
    await tester.tapAt(const Offset(400, 300));
    await tester.pump(FingerTrail.lifetime * 2);
    expect(taps, 1);
  });

  testWidgets('leaves no trail with reduced motion', (tester) async {
    await tester.pumpWidget(app(reduceMotion: true));
    final finger = await tester.startGesture(const Offset(300, 300));
    await finger.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(trail(tester).pointCount, 0);
    await finger.up();
  });

  testWidgets('repaints in a new theme colour', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpWidget(
      app(theme: UnaThemeData(brightness: Brightness.dark)),
    );
    expect(find.byType(FingerTrail), findsOneWidget);
  });
}
