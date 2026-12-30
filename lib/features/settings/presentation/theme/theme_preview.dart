import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/theme/app_theme_look.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A small screen drawn in [theme]: its page, a card with a title, a
/// switch and a primary button, so its colours and corners show at a
/// glance. Tapping it picks the theme.
class ThemePreview extends StatelessWidget {
  const new({
    required this.theme,
    required this.brightness,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final AppTheme theme;
  final Brightness brightness;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outer = UnaTheme.of(context);
    final data = theme.data(brightness, haptics: false);
    final scheme = data.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: theme.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: UnaColumn(
          gap: GapSize.sm,
          children: [
            AnimatedContainer(
              duration: Motion.of(context).normal,
              curve: Motion.of(context).standard,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  width: 2,
                  color: selected
                      ? outer.colorScheme.primary
                      : const Color(0x00000000),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: UnaTheme(
                  data: data,
                  child: ColoredBox(
                    color: scheme.background,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: _MiniCard(scheme: scheme, radius: data.radius),
                    ),
                  ),
                ),
              ),
            ),
            UnaRow(
              gap: GapSize.xs,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected)
                  Icon(
                    PhosphorIconsBold.check,
                    size: 14,
                    color: outer.colorScheme.primary,
                  ),
                Text(theme.label, style: outer.textTheme.small),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const new({required this.scheme, required this.radius});

  final UnaColorScheme scheme;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    Widget line(double width, Color color) => Container(
      width: width,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.card,
        borderRadius: radius,
        border: Border.all(color: scheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 5,
                    children: [
                      line(52, scheme.foreground),
                      line(36, scheme.mutedForeground),
                    ],
                  ),
                ),
                // A switch that is on.
                Container(
                  width: 24,
                  height: 14,
                  padding: const EdgeInsets.all(2),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Container(
                    width: 10,
                    decoration: BoxDecoration(
                      color: scheme.primaryForeground,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              spacing: 6,
              children: [
                Container(
                  height: 18,
                  width: 46,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: radius,
                  ),
                ),
                Container(
                  height: 18,
                  width: 30,
                  decoration: BoxDecoration(
                    color: scheme.accent,
                    borderRadius: radius,
                    border: Border.all(color: scheme.accentBorder),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
