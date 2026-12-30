import 'package:air_remote/core/ui/press_key.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  late List<String> calls;

  setUp(() => calls = []);

  Widget key({bool pressed = false, bool circle = false}) => UnaApp(
    home: Center(
      child: PressKey(
        pressed: pressed,
        fill: const Color(0xFF000000),
        foreground: const Color(0xFFFFFFFF),
        border: const Color(0xFF888888),
        circle: circle,
        semanticLabel: 'Key',
        onDown: () => calls.add('down'),
        onUp: () => calls.add('up'),
        onCancel: () => calls.add('cancel'),
        child: const Text('A'),
      ),
    ),
  );

  BoxDecoration decoration(WidgetTester tester) =>
      tester
              .widget<AnimatedContainer>(find.byType(AnimatedContainer))
              .decoration!
          as BoxDecoration;

  testWidgets('reports down, up and cancel', (tester) async {
    await tester.pumpWidget(key());
    final finger = await tester.startGesture(tester.getCenter(find.text('A')));
    await finger.up();
    final other = await tester.startGesture(tester.getCenter(find.text('A')));
    await other.cancel();
    expect(calls, ['down', 'up', 'down', 'cancel']);
  });

  testWidgets('is a labelled button, square or round', (tester) async {
    await tester.pumpWidget(key());
    expect(find.bySemanticsLabel(RegExp('^Key')), findsOneWidget);
    expect(decoration(tester).shape, BoxShape.rectangle);
    await tester.pumpWidget(key(circle: true));
    expect(decoration(tester).shape, BoxShape.circle);
  });

  testWidgets('springs in while pressed', (tester) async {
    await tester.pumpWidget(key(pressed: true));
    expect(tester.widget<PressScale>(find.byType(PressScale)).pressed, isTrue);
    expect(
      tester.widget<PressScale>(find.byType(PressScale)).scale,
      PressKey.pressedScale,
    );
  });
}
