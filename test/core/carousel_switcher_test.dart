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

  testWidgets('both pages move as one strip', (tester) async {
    await tester.pumpWidget(page(0));
    await tester.pumpWidget(page(1));
    for (final ms in [30, 80, 150]) {
      await tester.pump(Duration(milliseconds: ms));
      final gap =
          tester.getTopLeft(find.byKey(const ValueKey(1))).dx -
          tester.getTopLeft(find.byKey(const ValueKey(0))).dx;
      // The new page sits exactly one page width after the old one.
      expect(gap, moreOrLessEquals(300));
    }
    await tester.pumpAndSettle();
  });

  testWidgets('the outgoing page does not take touches', (tester) async {
    await tester.pumpWidget(page(0));
    await tester.pumpWidget(page(1));
    await tester.pump(const Duration(milliseconds: 30));
    expect(
      find.ancestor(
        of: find.text('page 0'),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
    await tester.pumpAndSettle();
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
