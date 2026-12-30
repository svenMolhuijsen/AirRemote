import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_sensitivity.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/gestures/pointer_gestures.dart';
import 'package:air_remote/features/remote/presentation/widgets/compact_keyboard.dart';
import 'package:air_remote/features/remote/presentation/widgets/finger_trail.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_buttons.dart';
import 'package:air_remote/features/remote/presentation/widgets/touch_surface.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The mouse: the gyro moves the pointer for as long as this panel is shown,
/// and a finger on the surface moves it too, at the same time.
///
/// On the surface a touch is a click only when the finger did not move and
/// is lifted; holding still selects, two fingers scroll. Below it sit the
/// left and right click buttons, a switch for the gyro, a switch for a
/// small keyboard and the sensitivity.
class PointerPanel extends StatefulWidget {
  const new({super.key});

  @override
  State<PointerPanel> createState() => _PointerPanelState();
}

class _PointerPanelState extends State<PointerPanel> {
  late final PointerCubit _cubit;

  late final PointerGestures _gestures;
  bool _keyboardOpen = false;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<PointerCubit>();
    _gestures = PointerGestures(
      onDrag: (delta) => _cubit.dragBy(delta.dx, delta.dy),
      onScroll: (delta) => _cubit.scrollBy(delta.dx, delta.dy),
      onClick: () {
        Haptics.impact(context);
        _cubit.click(PointerButton.left);
      },
      onSelectionStart: () {
        Haptics.selection(context);
        setState(() {});
        _cubit.beginSelection();
      },
      onSelectionEnd: () {
        Haptics.selection(context);
        setState(() {});
        _cubit.endSelection();
      },
      onScrollDetent: () => Haptics.selection(context),
    );
    unawaited(_cubit.show());
  }

  @override
  void dispose() {
    _gestures.dispose();
    unawaited(_cubit.hide());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final state = context.watch<PointerCubit>().state;
    final settings = context.watch<SettingsCubit>();
    final prefs = settings.state.settings;

    return UnaColumn(
      gap: GapSize.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: TouchSurface(
            // A fading light follows the finger.
            child: FingerTrail(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (e) => _gestures.down(e.pointer, e.position),
                onPointerMove: (e) => _gestures.move(e.pointer, e.position),
                onPointerUp: (e) => _gestures.up(e.pointer),
                onPointerCancel: (e) => _gestures.cancel(e.pointer),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: UnaColumn(
                      gap: GapSize.sm,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIconsRegular.cursor,
                          size: 40,
                          color: state.gyroActive
                              ? theme.colorScheme.primary
                              : theme.colorScheme.mutedForeground,
                        ),
                        Text(
                          _gestures.selecting
                              ? l10n.selecting
                              : prefs.gyroEnabled
                              ? l10n.pointerHint
                              : l10n.pointerHintNoGyro,
                          textAlign: TextAlign.center,
                          style: _gestures.selecting
                              ? theme.textTheme.large
                              : theme.textTheme.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_keyboardOpen) const CompactKeyboard(),
        const PointerButtons(),
        UnaRow(
          gap: GapSize.sm,
          children: [
            // A short pause for the air mouse; gone when it is off in the
            // settings.
            if (prefs.gyroEnabled)
              UnaToggle(
                variant: UnaToggleVariant.outline,
                value: !state.gyroPaused,
                semanticLabel: l10n.gyroPause,
                onChanged: (moving) {
                  Haptics.selection(context);
                  unawaited(_cubit.setGyroPaused(paused: !moving));
                },
                child: Icon(
                  state.gyroPaused
                      ? PhosphorIconsRegular.pause
                      : PhosphorIconsRegular.compass,
                ),
              ),
            UnaToggle(
              variant: UnaToggleVariant.outline,
              value: _keyboardOpen,
              semanticLabel: l10n.modeKeyboard,
              onChanged: (open) {
                Haptics.selection(context);
                setState(() => _keyboardOpen = open);
              },
              child: const Icon(PhosphorIconsRegular.keyboard),
            ),
            const SizedBox(width: 4),
            Text(l10n.sensitivity, style: theme.textTheme.small),
            Expanded(
              child: UnaSlider(
                value: prefs.sensitivity,
                min: PointerSensitivity.min,
                max: PointerSensitivity.max,
                onChanged: settings.setSensitivity,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
