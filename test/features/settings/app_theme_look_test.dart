import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/theme/app_theme_look.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  test('every theme has a name, a style and both brightnesses', () {
    final names = <String>{};
    for (final theme in AppTheme.values) {
      names.add(theme.label);
      expect(StyleTokens.all, contains(theme.style));
      for (final brightness in Brightness.values) {
        final data = theme.data(brightness, haptics: true);
        expect(data.colorScheme, theme.scheme(brightness));
      }
      // Light and dark really differ.
      expect(
        theme.scheme(Brightness.light).background,
        isNot(theme.scheme(Brightness.dark).background),
      );
    }
    expect(names, hasLength(AppTheme.values.length));
  });

  test('the themes do not all share one primary colour', () {
    final primaries = {
      for (final theme in AppTheme.values)
        theme.scheme(Brightness.light).primary,
    };
    expect(primaries, hasLength(AppTheme.values.length));
  });

  test('the four shapes have clearly different corners', () {
    final corners = {
      for (final theme in AppTheme.values) theme.shape: theme.corner,
    };
    expect(corners, {
      ThemeShape.sharp: 0,
      ThemeShape.crisp: 4,
      ThemeShape.rounded: 12,
      ThemeShape.soft: 20,
    });
    for (final theme in AppTheme.values) {
      expect(
        theme.data(Brightness.light, haptics: true).radius,
        BorderRadius.circular(theme.corner),
      );
    }
  });
}
