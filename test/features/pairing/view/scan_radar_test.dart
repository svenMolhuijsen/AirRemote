import 'package:air_remote/features/pairing/presentation/view/scan_radar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  Widget radar({bool reduceMotion = false, UnaThemeData? theme}) => UnaApp(
    theme: theme ?? UnaThemeData(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: const Center(child: ScanRadar(label: 'Looking')),
    ),
  );

  testWidgets('keeps the rings moving while shown', (tester) async {
    await tester.pumpWidget(radar());
    expect(find.text('Looking'), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(ScanRadar.period * 2);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('stands still with reduced motion', (tester) async {
    await tester.pumpWidget(radar(reduceMotion: true));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('starts moving again when reduced motion is turned off', (
    tester,
  ) async {
    await tester.pumpWidget(radar(reduceMotion: true));
    await tester.pumpWidget(radar());
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('can hold an icon in the middle', (tester) async {
    await tester.pumpWidget(
      const UnaApp(
        home: Center(
          child: ScanRadar(
            label: 'Connecting',
            centre: Icon(PhosphorIconsRegular.bluetooth),
          ),
        ),
      ),
    );
    expect(find.byIcon(PhosphorIconsRegular.bluetooth), findsOneWidget);
    // The middle changes size, so the rings are drawn again.
    await tester.pumpWidget(radar());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byIcon(PhosphorIconsRegular.bluetooth), findsNothing);
  });

  testWidgets('repaints in a new theme colour', (tester) async {
    await tester.pumpWidget(radar());
    await tester.pumpWidget(
      radar(theme: UnaThemeData(brightness: Brightness.dark)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ScanRadar), findsOneWidget);
  });
}
