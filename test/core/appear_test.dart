import 'package:air_remote/core/ui/appear.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  Widget app(Widget child, {bool reduceMotion = false}) => UnaApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Center(child: child),
    ),
  );

  double opacityOf(WidgetTester tester, String text) => tester
      .widget<Opacity>(
        find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
      )
      .opacity;

  testWidgets('fades in and comes to rest', (tester) async {
    await tester.pumpWidget(app(const Appear(child: Text('Hi'))));
    expect(opacityOf(tester, 'Hi'), 0);
    await tester.pumpAndSettle();
    expect(opacityOf(tester, 'Hi'), 1);
  });

  testWidgets('a later item waits for the ones before it', (tester) async {
    await tester.pumpWidget(
      app(
        const Column(
          children: [
            Appear(child: Text('First')),
            Appear(index: 4, child: Text('Fifth')),
          ],
        ),
      ),
    );
    await tester.pump(Appear.stagger * 3);
    expect(opacityOf(tester, 'First'), greaterThan(0));
    expect(opacityOf(tester, 'Fifth'), 0);
    await tester.pumpAndSettle();
    expect(opacityOf(tester, 'Fifth'), 1);
  });

  testWidgets('is there at once with reduced motion', (tester) async {
    await tester.pumpWidget(
      app(const Appear(index: 3, child: Text('Hi')), reduceMotion: true),
    );
    expect(opacityOf(tester, 'Hi'), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('does not start again on a rebuild', (tester) async {
    await tester.pumpWidget(app(const Appear(child: Text('Hi'))));
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(const Appear(child: Text('Hi'))));
    expect(opacityOf(tester, 'Hi'), 1);
  });
}
