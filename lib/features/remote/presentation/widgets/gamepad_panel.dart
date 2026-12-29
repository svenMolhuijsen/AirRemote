import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/presentation/cubit/gamepad_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_parts.dart';
import 'package:air_remote/features/remote/presentation/widgets/joystick.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// A landscape gamepad: shoulder keys on top, D-pad and left stick on the
/// left, face buttons and right stick on the right, Select and Start in the
/// middle, on a pill-shaped body.
///
/// The screen does not rotate, so nothing else on it moves. The controller
/// is drawn a quarter turn clockwise instead: turn the phone sideways, top
/// to the left, and it stands upright with the mode bar along the side.
class GamepadPanel extends StatelessWidget {
  const new({super.key});

  /// The size of one D-pad or face button cell.
  static const cell = 50.0;

  /// Marks the controller body, for tests.
  static const Key bodyKey = ValueKey('gamepad-body');

  /// The height of the L1 and R1 keys.
  static const shoulderHeight = 36.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final cubit = context.read<GamepadCubit>();
    final held = context.watch<GamepadCubit>().state;

    // The classic face button colours, from una's hue palettes so they
    // follow light and dark mode.
    Color hue(UnaChartPalette palette) => palette.of(theme.brightness).first;

    GamepadKey key(
      GamepadButton button,
      Widget child, {
      Color? color,
      double width = cell,
      double height = cell,
      BorderRadius? borderRadius,
      bool circle = false,
    }) => GamepadKey(
      held: held.contains(button),
      color: color,
      width: width,
      height: height,
      borderRadius: borderRadius,
      circle: circle,
      onDown: () => cubit.press(button),
      onUp: () => cubit.release(button),
      child: child,
    );

    const arm = Radius.circular(14);
    final dpad = KeyCross(
      cell: cell,
      top: key(
        GamepadButton.dpadUp,
        const Icon(PhosphorIconsBold.caretUp),
        borderRadius: const BorderRadius.vertical(top: arm),
      ),
      left: key(
        GamepadButton.dpadLeft,
        const Icon(PhosphorIconsBold.caretLeft),
        borderRadius: const BorderRadius.horizontal(left: arm),
      ),
      right: key(
        GamepadButton.dpadRight,
        const Icon(PhosphorIconsBold.caretRight),
        borderRadius: const BorderRadius.horizontal(right: arm),
      ),
      bottom: key(
        GamepadButton.dpadDown,
        const Icon(PhosphorIconsBold.caretDown),
        borderRadius: const BorderRadius.vertical(bottom: arm),
      ),
    );

    final face = KeyCross(
      cell: cell,
      hub: false,
      top: key(
        GamepadButton.y,
        const Text('Y'),
        color: hue(UnaChartPalette.amber),
        circle: true,
      ),
      left: key(
        GamepadButton.x,
        const Text('X'),
        color: hue(UnaChartPalette.blue),
        circle: true,
      ),
      right: key(
        GamepadButton.b,
        const Text('B'),
        color: hue(UnaChartPalette.red),
        circle: true,
      ),
      bottom: key(
        GamepadButton.a,
        const Text('A'),
        color: hue(UnaChartPalette.green),
        circle: true,
      ),
    );

    Widget shoulder(GamepadButton button, String label) => key(
      button,
      Text(label),
      width: 132,
      height: shoulderHeight,
      borderRadius: theme.radii.full,
    );

    Widget pill(GamepadButton button, String label) => key(
      button,
      Text(label, style: theme.textTheme.small),
      width: 76,
      height: 30,
      borderRadius: theme.radii.full,
    );

    final body = DecoratedBox(
      key: bodyKey,
      decoration: BoxDecoration(
        color: scheme.card,
        borderRadius: theme.radii.full,
        border: Border.all(color: scheme.border),
        boxShadow: [
          BoxShadow(
            color: scheme.foreground.withValues(alpha: .08),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 28),
        child: UnaRow(
          gap: GapSize.xl,
          mainAxisSize: MainAxisSize.min,
          children: [
            dpad,
            Padding(
              padding: const EdgeInsets.only(top: 64),
              child: Joystick(
                onChanged: (x, y) => cubit.moveStick(GamepadStick.left, x, y),
                onEdge: () => Haptics.selection(context),
              ),
            ),
            UnaColumn(
              gap: GapSize.sm,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  PhosphorIconsFill.gameController,
                  size: 22,
                  color: scheme.mutedForeground,
                ),
                const SizedBox(height: 4),
                pill(GamepadButton.select, l10n.gamepadSelect),
                pill(GamepadButton.start, l10n.gamepadStart),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 64),
              child: Joystick(
                onChanged: (x, y) => cubit.moveStick(GamepadStick.right, x, y),
                onEdge: () => Haptics.selection(context),
              ),
            ),
            face,
          ],
        ),
      ),
    );

    // Turned a quarter, then scaled to fill the panel without overflowing.
    return RotatedBox(
      quarterTurns: 1,
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(8),
          // As wide as the body, so the shoulders sit over its ends.
          child: IntrinsicWidth(
            child: UnaColumn(
              gap: GapSize.sm,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 56),
                  child: UnaRow(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      shoulder(GamepadButton.l1, 'L1'),
                      shoulder(GamepadButton.r1, 'R1'),
                    ],
                  ),
                ),
                body,
                // As tall as the shoulder row, so the body sits in the
                // middle of the panel.
                const SizedBox(height: shoulderHeight),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
