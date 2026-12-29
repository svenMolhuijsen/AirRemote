import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/presentation/cubit/gamepad_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/joystick.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// A landscape gamepad: D-pad and left stick on the left, face buttons and
/// right stick on the right, Start and Select in the middle. While it is
/// shown the phone turns sideways and hides the system bars.
class GamepadPanel extends StatefulWidget {
  const new({super.key});

  static const List<DeviceOrientation> landscape = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  static const List<DeviceOrientation> portrait = [
    DeviceOrientation.portraitUp,
  ];

  @override
  State<GamepadPanel> createState() => _GamepadPanelState();
}

class _GamepadPanelState extends State<GamepadPanel> {
  @override
  void initState() {
    super.initState();
    unawaited(SystemChrome.setPreferredOrientations(GamepadPanel.landscape));
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setPreferredOrientations(GamepadPanel.portrait));
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<GamepadCubit>();
    final held = context.watch<GamepadCubit>().state;
    final brightness = UnaTheme.of(context).brightness;

    // The classic face button colours, from una's hue palettes so they
    // follow light and dark mode.
    Color hue(UnaChartPalette palette) => palette.of(brightness).first;

    Widget pad(GamepadButton button, Widget child, {Color? color}) =>
        _PadButton(
          held: held.contains(button),
          color: color,
          onDown: () => cubit.press(button),
          onUp: () => cubit.release(button),
          child: child,
        );

    Widget icon(IconData data) => Icon(data, size: 20);

    final leftSide = UnaColumn(
      gap: GapSize.lg,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        pad(GamepadButton.l1, const Text('L1')),
        UnaRow(
          gap: GapSize.xl,
          mainAxisSize: MainAxisSize.min,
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
            Joystick(
              onChanged: (x, y) => cubit.moveStick(GamepadStick.left, x, y),
              onEdge: () => Haptics.selection(context),
            ),
          ],
        ),
      ],
    );

    final rightSide = UnaColumn(
      gap: GapSize.lg,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        pad(GamepadButton.r1, const Text('R1')),
        UnaRow(
          gap: GapSize.xl,
          mainAxisSize: MainAxisSize.min,
          children: [
            Joystick(
              onChanged: (x, y) => cubit.moveStick(GamepadStick.right, x, y),
              onEdge: () => Haptics.selection(context),
            ),
            _Cross(
              top: pad(
                GamepadButton.y,
                const Text('Y'),
                color: hue(UnaChartPalette.amber),
              ),
              left: pad(
                GamepadButton.x,
                const Text('X'),
                color: hue(UnaChartPalette.blue),
              ),
              right: pad(
                GamepadButton.b,
                const Text('B'),
                color: hue(UnaChartPalette.red),
              ),
              bottom: pad(
                GamepadButton.a,
                const Text('A'),
                color: hue(UnaChartPalette.green),
              ),
            ),
          ],
        ),
      ],
    );

    // Scales down instead of overflowing, for example while the phone is
    // still turning.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: UnaRow(
        gap: GapSize.xl,
        mainAxisSize: MainAxisSize.min,
        children: [
          leftSide,
          UnaColumn(
            gap: GapSize.sm,
            mainAxisSize: MainAxisSize.min,
            children: [
              pad(GamepadButton.select, Text(l10n.gamepadSelect)),
              pad(GamepadButton.start, Text(l10n.gamepadStart)),
            ],
          ),
          rightSide,
        ],
      ),
    );
  }
}

/// A button that reports pointer down and up, to mirror a real gamepad.
/// With a [color] it shows a coloured label and fills with that colour
/// while held.
class _PadButton extends StatelessWidget {
  const new({
    required this.held,
    required this.onDown,
    required this.onUp,
    required this.child,
    this.color,
  });

  final bool held;
  final Color? color;
  final VoidCallback onDown;
  final VoidCallback onUp;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    final background = UnaTheme.of(context).colorScheme.background;
    final Widget button;
    if (color == null) {
      button = held
          ? UnaButton(onPressed: () {}, child: child)
          : UnaButton.outline(onPressed: () {}, child: child);
    } else {
      button = held
          ? UnaButton(
              onPressed: () {},
              style: UnaButtonTheme(
                backgroundColor: color,
                hoverBackgroundColor: color,
                pressedBackgroundColor: color,
                foregroundColor: background,
                hoverForegroundColor: background,
                pressedForegroundColor: background,
              ),
              child: child,
            )
          : UnaButton.outline(
              onPressed: () {},
              style: UnaButtonTheme(
                foregroundColor: color,
                hoverForegroundColor: color,
                pressedForegroundColor: color,
              ),
              child: child,
            );
    }
    return Listener(
      onPointerDown: (_) {
        Haptics.selection(context);
        onDown();
      },
      onPointerUp: (_) => onUp(),
      onPointerCancel: (_) => onUp(),
      child: button,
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
