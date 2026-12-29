import 'package:air_remote/core/ui/carousel_switcher.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  Widget page(int index, {Motion? motion}) => UnaApp(
    theme: UnaThemeData(motion: motion),
    home: Center(
      child: SizedBox(
        width: 300,
        height: 200,
        child: CarouselSwitcher(index: index, child: Text('page $index')),
      ),
    ),
  );

  double left(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dx;

  testWidgets('a higher page comes in from the right', (tester) async {
    await tester.pumpWidget(page(0));
    final rest = left(tester, 'page 0');

    await tester.pumpWidget(page(1));
    await tester.pump(const Duration(milliseconds: 60));
    expect(left(tester, 'page 1'), greaterThan(rest));
    expect(left(tester, 'page 0'), lessThan(rest));

    await tester.pumpAndSettle();
    expect(find.text('page 0'), findsNothing);
    expect(left(tester, 'page 1'), rest);
  });

  testWidgets('a lower page comes in from the left', (tester) async {
    await tester.pumpWidget(page(2));
    final rest = left(tester, 'page 2');

    await tester.pumpWidget(page(1));
    await tester.pump(const Duration(milliseconds: 60));
    expect(left(tester, 'page 1'), lessThan(rest));
    expect(left(tester, 'page 2'), greaterThan(rest));
    await tester.pumpAndSettle();
  });

  testWidgets('the same index keeps the page in place', (tester) async {
    await tester.pumpWidget(page(1));
    await tester.pumpWidget(page(1));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('page 1'), findsOneWidget);
  });

  testWidgets('switches at once under reduced motion', (tester) async {
    const reduced = Motion(reduced: true);
    await tester.pumpWidget(page(0, motion: reduced));
    await tester.pumpWidget(page(1, motion: reduced));
    await tester.pump();
    expect(find.text('page 0'), findsNothing);
    expect(find.text('page 1'), findsOneWidget);
  });
}
