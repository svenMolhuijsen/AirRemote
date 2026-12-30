import 'package:air_remote/core/ui/dot_pattern.dart';
import 'package:air_remote/features/remote/presentation/widgets/touch_surface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  Widget app({required bool dots, UnaThemeData? theme}) => UnaApp(
    theme: theme ?? UnaThemeData(),
    home: Center(
      child: SizedBox.square(
        dimension: 200,
        child: TouchSurface(dots: dots, child: const SizedBox.expand()),
      ),
    ),
  );

  testWidgets('a surface can carry a dot grid', (tester) async {
    await tester.pumpWidget(app(dots: true));
    expect(find.byType(DotPattern), findsOneWidget);
    // A new colour repaints the dots.
    await tester.pumpWidget(
      app(dots: true, theme: UnaThemeData(brightness: Brightness.dark)),
    );
    expect(find.byType(DotPattern), findsOneWidget);
  });

  testWidgets('without dots it stays plain', (tester) async {
    await tester.pumpWidget(app(dots: false));
    expect(find.byType(DotPattern), findsNothing);
  });
}
