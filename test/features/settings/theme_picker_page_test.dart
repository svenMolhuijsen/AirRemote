import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/features/settings/presentation/theme/app_theme_look.dart';
import 'package:air_remote/features/settings/presentation/theme/theme_picker_page.dart';
import 'package:air_remote/features/settings/presentation/theme/theme_preview.dart';
import 'package:air_remote/features/settings/presentation/view/settings_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../helpers/helpers.dart';

void main() {
  late Mocks mocks;

  setUp(() => mocks = Mocks());

  testWidgets('shows every theme and marks the chosen one', (tester) async {
    when(() => mocks.settings.state).thenReturn(
      const SettingsState(settings: AppSettings(theme: AppTheme.forest)),
    );
    await tester.pumpScreen(mocks, const ThemePickerPage());
    expect(find.byType(ThemePreview), findsNWidgets(AppTheme.values.length));
    final chosen = tester.widget<ThemePreview>(
      find.byWidgetPredicate(
        (w) => w is ThemePreview && w.theme == AppTheme.forest,
      ),
    );
    expect(chosen.selected, isTrue);
    expect(find.byIcon(PhosphorIconsBold.check), findsOneWidget);
    for (final caption in [
      'Sharp corners',
      'Crisp corners',
      'Rounded',
      'Soft and round',
    ]) {
      expect(find.text(caption), findsWidgets);
    }
  });

  testWidgets('a tap picks the theme', (tester) async {
    await tester.pumpScreen(mocks, const ThemePickerPage());
    await tester.tap(find.text(AppTheme.iris.label));
    verify(() => mocks.settings.setTheme(AppTheme.iris)).called(1);
  });

  for (final (appearance, brightness) in [
    (Appearance.light, Brightness.light),
    (Appearance.dark, Brightness.dark),
    (Appearance.system, Brightness.light),
  ]) {
    testWidgets('previews ${appearance.name} as ${brightness.name}', (
      tester,
    ) async {
      when(() => mocks.settings.state).thenReturn(
        SettingsState(settings: AppSettings(appearance: appearance)),
      );
      await tester.pumpScreen(mocks, const ThemePickerPage());
      final preview = tester.widget<ThemePreview>(
        find.byType(ThemePreview).first,
      );
      expect(preview.brightness, brightness);
    });
  }

  testWidgets('the settings open the picker', (tester) async {
    await tester.pumpScreen(mocks, const SettingsPage());
    expect(find.text('Slate'), findsOneWidget);
    await tester.tap(find.text('Theme'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ThemePickerPage), findsOneWidget);
  });

  testWidgets('the first row starts below the app bar', (tester) async {
    await tester.pumpScreen(mocks, const ThemePickerPage());
    final bar = tester.getBottomLeft(find.byType(UnaAppBar)).dy;
    final first = tester.getTopLeft(find.byType(ThemePreview).first).dy;
    expect(first, greaterThanOrEqualTo(bar));
  });
}
