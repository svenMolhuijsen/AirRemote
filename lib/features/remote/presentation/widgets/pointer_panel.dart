import 'dart:async';

import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_sensitivity.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/compact_keyboard.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_buttons.dart';
import 'package:air_remote/features/remote/presentation/widgets/touch_surface.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/gestures.dart';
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

  /// Finger travel, in logical pixels, that still counts as a tap. Movement
  /// inside it is held back, so a click lands where the pointer was.
  static const clickSlop = 8.0;

  /// How long a still finger rests before a selection starts.
  static const Duration holdDelay = kLongPressTimeout;

  @override
  State<PointerPanel> createState() => _PointerPanelState();
}

class _PointerPanelState extends State<PointerPanel> {
  late final PointerCubit _cubit;

  final Map<int, Offset> _fingers = {};
  Offset _heldBack = Offset.zero;
  double _travel = 0;
  double _scrollTravel = 0;
  bool _moved = false;
  bool _multiTouch = false;
  bool _selecting = false;
  bool _keyboardOpen = false;
  Timer? _hold;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<PointerCubit>();
    unawaited(_cubit.show());
  }

  @override
  void dispose() {
    _hold?.cancel();
    unawaited(_cubit.hide());
    super.dispose();
  }

  void _onDown(PointerDownEvent event) {
    _fingers[event.pointer] = event.position;
    if (_fingers.length == 1) {
      _travel = 0;
      _scrollTravel = 0;
      _heldBack = Offset.zero;
      _moved = false;
      _multiTouch = false;
      _hold = Timer(PointerPanel.holdDelay, _beginSelection);
    } else {
      _multiTouch = true;
      _hold?.cancel();
    }
  }

  void _onMove(PointerMoveEvent event) {
    final last = _fingers[event.pointer];
    if (last == null) return;
    final delta = event.position - last;
    _fingers[event.pointer] = event.position;

    if (_multiTouch) {
      // Each finger reports its own move; share the scroll between them.
      _scroll(delta / _fingers.length.toDouble());
      return;
    }

    _travel += delta.distance;
    if (_moved) {
      _cubit.dragBy(delta.dx, delta.dy);
      return;
    }
    _heldBack += delta;
    if (_travel > PointerPanel.clickSlop) {
      _moved = true;
      _hold?.cancel();
      _cubit.dragBy(_heldBack.dx, _heldBack.dy);
      _heldBack = Offset.zero;
    }
  }

  void _onUp(PointerUpEvent event) {
    _fingers.remove(event.pointer);
    if (_fingers.isNotEmpty) return;
    _hold?.cancel();
    if (_selecting) {
      _endSelection();
    } else if (!_moved && !_multiTouch) {
      Haptics.impact(context);
      _cubit.click(PointerButton.left);
    }
  }

  void _onCancel(PointerCancelEvent event) {
    _fingers.remove(event.pointer);
    if (_fingers.isNotEmpty) return;
    _hold?.cancel();
    if (_selecting) _endSelection();
  }

  void _beginSelection() {
    Haptics.selection(context);
    setState(() => _selecting = true);
    _cubit.beginSelection();
  }

  void _endSelection() {
    Haptics.selection(context);
    setState(() => _selecting = false);
    _cubit.endSelection();
  }

  void _scroll(Offset delta) {
    _cubit.scrollBy(delta.dx, delta.dy);
    _scrollTravel += delta.distance;
    if (_scrollTravel >= HapticPatterns.scrollDetent) {
      _scrollTravel %= HapticPatterns.scrollDetent;
      Haptics.selection(context);
    }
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
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _onDown,
              onPointerMove: _onMove,
              onPointerUp: _onUp,
              onPointerCancel: _onCancel,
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
                        _selecting
                            ? l10n.selecting
                            : prefs.gyroEnabled
                            ? l10n.pointerHint
                            : l10n.pointerHintNoGyro,
                        textAlign: TextAlign.center,
                        style: _selecting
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
