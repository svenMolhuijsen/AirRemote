import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/presentation/cubit/gamepad_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/joystick.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class GamepadPanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<GamepadCubit>();
    final held = context.watch<GamepadCubit>().state;

    Widget pad(GamepadButton button, Widget child) => _PadButton(
      held: held.contains(button),
      onDown: () => cubit.press(button),
      onUp: () => cubit.release(button),
      child: child,
    );

    Widget icon(IconData data) => Icon(data, size: 20);

    return UnaColumn(
      gap: GapSize.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        UnaRow(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            pad(GamepadButton.l1, const Text('L1')),
            pad(GamepadButton.r1, const Text('R1')),
          ],
        ),
        UnaRow(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Cross(
              top: pad(
                GamepadButton.dpadUp,
                icon(PhosphorIconsRegular.arrowUp),
              ),
              left: pad(
                GamepadButton.dpadLeft,
                icon(PhosphorIconsRegular.arrowLeft),
              ),
              right: pad(
                GamepadButton.dpadRight,
                icon(PhosphorIconsRegular.arrowRight),
              ),
              bottom: pad(
                GamepadButton.dpadDown,
                icon(PhosphorIconsRegular.arrowDown),
              ),
            ),
            _Cross(
              top: pad(GamepadButton.y, const Text('Y')),
              left: pad(GamepadButton.x, const Text('X')),
              right: pad(GamepadButton.b, const Text('B')),
              bottom: pad(GamepadButton.a, const Text('A')),
            ),
          ],
        ),
        UnaRow(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Joystick(
              onChanged: (x, y) => cubit.moveStick(GamepadStick.left, x, y),
              onEdge: () => Haptics.selection(context),
            ),
            UnaColumn(
              gap: GapSize.sm,
              children: [
                pad(GamepadButton.start, Text(l10n.gamepadStart)),
                pad(GamepadButton.select, Text(l10n.gamepadSelect)),
              ],
            ),
            Joystick(
              onChanged: (x, y) => cubit.moveStick(GamepadStick.right, x, y),
              onEdge: () => Haptics.selection(context),
            ),
          ],
        ),
      ],
    );
  }
}

/// A button that reports pointer down and up, to mirror a real gamepad.
class _PadButton extends StatelessWidget {
  const new({
    required this.held,
    required this.onDown,
    required this.onUp,
    required this.child,
  });

  final bool held;
  final VoidCallback onDown;
  final VoidCallback onUp;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        Haptics.selection(context);
        onDown();
      },
      onPointerUp: (_) => onUp(),
      onPointerCancel: (_) => onUp(),
      child: held
          ? UnaButton(onPressed: () {}, child: child)
          : UnaButton.outline(onPressed: () {}, child: child),
    );
  }
}

/// Four widgets laid out in a plus shape, for the D-pad and the face buttons.
class _Cross extends StatelessWidget {
  const new({
    required this.top,
    required this.left,
    required this.right,
    required this.bottom,
  });

  final Widget top;
  final Widget left;
  final Widget right;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    return UnaColumn(
      gap: GapSize.xs,
      mainAxisSize: MainAxisSize.min,
      children: [
        top,
        UnaRow(
          gap: GapSize.xl,
          mainAxisSize: MainAxisSize.min,
          children: [left, right],
        ),
        bottom,
      ],
    );
  }
}
