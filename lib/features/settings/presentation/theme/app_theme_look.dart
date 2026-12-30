import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// What each [AppTheme] looks like: an Una colour scheme for light and
/// dark, and an Una style that shapes every component (round, crisp,
/// pebble-soft or sharp).
///
/// Five use Una's own schemes; four are made from a seed colour with
/// `UnaColorScheme.fromSeed`, the way Una's theme editor builds one.
extension AppThemeLook on AppTheme {
  /// The name shown in the picker. Names, not words, so they stay the
  /// same in every language.
  String get label => switch (this) {
    AppTheme.slate => 'Slate',
    AppTheme.midnight => 'Midnight',
    AppTheme.iris => 'Iris',
    AppTheme.neon => 'Neon',
    AppTheme.forest => 'Forest',
    AppTheme.ember => 'Ember',
    AppTheme.sunset => 'Sunset',
    AppTheme.rose => 'Rose',
    AppTheme.graphite => 'Graphite',
  };

  /// The shape of the components.
  StyleTokens get style => switch (this) {
    AppTheme.slate || AppTheme.sunset => StyleTokens.fluid,
    AppTheme.midnight || AppTheme.ember => StyleTokens.crisp,
    AppTheme.iris || AppTheme.forest || AppTheme.rose => StyleTokens.pebble,
    AppTheme.neon || AppTheme.graphite => StyleTokens.sharp,
  };

  UnaColorScheme scheme(Brightness brightness) => switch (this) {
    AppTheme.slate => ColorSchemes.slate.of(brightness),
    AppTheme.iris => ColorSchemes.iris.of(brightness),
    AppTheme.forest => ColorSchemes.forest.of(brightness),
    AppTheme.ember => ColorSchemes.ember.of(brightness),
    AppTheme.rose => ColorSchemes.rose.of(brightness),
    AppTheme.graphite => ColorSchemes.graphite.of(brightness),
    // A clear blue on deep, cool navy greys.
    AppTheme.midnight => UnaColorScheme.fromSeed(
      const Color(0xFF3B82F6),
      brightness: brightness,
      neutral: const Color(0xFF1E293B),
    ),
    // Electric fuchsia on true greys, with sharp corners.
    AppTheme.neon => UnaColorScheme.fromSeed(
      const Color(0xFFD946EF),
      brightness: brightness,
      neutral: const Color(0xFF52525B),
    ),
    // Warm amber on stone.
    AppTheme.sunset => UnaColorScheme.fromSeed(
      const Color(0xFFF59E0B),
      brightness: brightness,
      neutral: const Color(0xFF78716C),
    ),
  };

  /// The whole Una theme for [brightness].
  UnaThemeData data(Brightness brightness, {required bool haptics}) =>
      UnaThemeData(
        brightness: brightness,
        colorScheme: scheme(brightness),
        style: style,
        haptics: haptics,
        motion: Motion.lively,
      );
}
