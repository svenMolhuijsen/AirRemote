import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// What the mouse pad shows: a cursor that lights up while the gyro moves
/// it, and a hint, or "Selecting" while a selection is held.
///
/// With the phone's keyboard up the pad gets short: the hint goes first,
/// then the icon, so nothing overflows.
class PointerPadHint extends StatelessWidget {
  const new({
    required this.selecting,
    required this.gyroEnabled,
    required this.gyroActive,
    super.key,
  });

  final bool selecting;
  final bool gyroEnabled;
  final bool gyroActive;

  /// The pad heights from which the icon, and then also the hint, fit.
  static const iconHeight = 96.0;
  static const hintHeight = 160.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: UnaColumn(
            gap: GapSize.sm,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (box.maxHeight >= iconHeight)
                Icon(
                  PhosphorIconsRegular.cursor,
                  size: 40,
                  color: gyroActive
                      ? theme.colorScheme.primary
                      : theme.colorScheme.mutedForeground,
                ),
              if (box.maxHeight >= hintHeight)
                Text(
                  selecting
                      ? l10n.selecting
                      : gyroEnabled
                      ? l10n.pointerHint
                      : l10n.pointerHintNoGyro,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: selecting
                      ? theme.textTheme.large
                      : theme.textTheme.muted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
