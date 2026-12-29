import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/presentation/cubit/gamepad_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/controller_body.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_parts.dart';
import 'package:air_remote/features/remote/presentation/widgets/joystick.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// A landscape gamepad shaped like an Xbox controller: LB and RB on top,
/// left stick high and D-pad low on the left, face buttons high and right
/// stick low on the right, View and Menu in the middle.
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

  /// The height of the LB and RB keys.
  static const shoulderHeight = 40.0;

  /// The size of the controller body before it is scaled to the panel.
  static const bodySize = Size(780, 420);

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
      width: 150,
      height: shoulderHeight,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
    );

    Widget small(GamepadButton button, IconData icon, String label) =>
        Semantics(
          label: label,
          child: key(
            button,
            Icon(icon, size: 16),
            width: 38,
            height: 38,
            circle: true,
          ),
        );

    const size = bodySize;
    const shoulderTop = 0.0;
    const bodyTop = shoulderHeight - 14;
    Widget at(double x, double y, double extent, Widget child) => Positioned(
      left: x * size.width - extent / 2,
      top: bodyTop + y * size.height - extent / 2,
      child: child,
    );

    final controller = SizedBox(
      width: size.width,
      // The shoulders peek out above the body; the same space below keeps
      // the body in the middle.
      height: size.height + 2 * bodyTop,
      child: Stack(
        children: [
          Positioned(
            left: .14 * size.width,
            top: shoulderTop,
            child: shoulder(GamepadButton.l1, 'LB'),
          ),
          Positioned(
            right: .14 * size.width,
            top: shoulderTop,
            child: shoulder(GamepadButton.r1, 'RB'),
          ),
          const Positioned(
            left: 0,
            top: bodyTop,
            child: ControllerBody(key: bodyKey, size: size),
          ),
          // The Xbox layout: left stick high, D-pad low and inwards; face
          // buttons high, right stick low and inwards.
          at(
            .22,
            .33,
            Joystick.defaultSize,
            Joystick(
              onChanged: (x, y) => cubit.moveStick(GamepadStick.left, x, y),
              onEdge: () => Haptics.selection(context),
            ),
          ),
          at(.37, .56, cell * 3, dpad),
          at(.78, .33, cell * 3, face),
          at(
            .63,
            .56,
            Joystick.defaultSize,
            Joystick(
              onChanged: (x, y) => cubit.moveStick(GamepadStick.right, x, y),
              onEdge: () => Haptics.selection(context),
            ),
          ),
          at(
            .5,
            .17,
            44,
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.muted,
                border: Border.all(color: scheme.border),
              ),
              child: SizedBox.square(
                dimension: 44,
                child: Icon(
                  PhosphorIconsFill.gameController,
                  size: 22,
                  color: scheme.mutedForeground,
                ),
              ),
            ),
          ),
          at(
            .44,
            .33,
            38,
            small(
              GamepadButton.select,
              PhosphorIconsRegular.copy,
              l10n.gamepadSelect,
            ),
          ),
          at(
            .56,
            .33,
            38,
            small(
              GamepadButton.start,
              PhosphorIconsRegular.list,
              l10n.gamepadStart,
            ),
          ),
        ],
      ),
    );

    // Turned a quarter, then scaled to fill the panel without overflowing.
    return RotatedBox(
      quarterTurns: 1,
      child: FittedBox(
        child: Padding(padding: const EdgeInsets.all(8), child: controller),
      ),
    );
  }
}
