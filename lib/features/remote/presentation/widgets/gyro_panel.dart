import 'dart:async';

import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/touch_surface.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Moves the pointer with the phone while this panel is shown. On the whole
/// surface a tap is a left click, a double tap a right click, and press and
/// hold selects: the left button stays down while the phone moves the
/// pointer. The pointer holds still while a tap is being recognised.
class GyroPanel extends StatefulWidget {
  const new({super.key});

  /// Waits for a possible second tap before the pointer moves again.
  static const resumeDelay = Duration(milliseconds: 350);

  @override
  State<GyroPanel> createState() => _GyroPanelState();
}

class _GyroPanelState extends State<GyroPanel> {
  late final PointerCubit _cubit;
  Timer? _resume;

  void _onDown() {
    _resume?.cancel();
    _cubit.pauseGyro();
  }

  void _onUp() {
    if (_cubit.state.selecting) return;
    _resume?.cancel();
    _resume = Timer(GyroPanel.resumeDelay, _cubit.resumeGyro);
  }

  void _resumeNow() {
    _resume?.cancel();
    _cubit.resumeGyro();
  }

  @override
  void initState() {
    super.initState();
    _cubit = context.read<PointerCubit>();
    unawaited(_cubit.startGyro());
  }

  @override
  void dispose() {
    _resume?.cancel();
    unawaited(_cubit.stopGyro());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final state = context.watch<PointerCubit>().state;
    final moving = state.gyroActive && !state.gyroPaused;
    final selecting = state.selecting;

    return UnaColumn(
      gap: GapSize.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: TouchSurface(
            child: Listener(
              onPointerDown: (_) => _onDown(),
              onPointerUp: (_) => _onUp(),
              onPointerCancel: (_) {
                _cubit.endSelection();
                _resumeNow();
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Haptics.impact(context);
                  _cubit.click(PointerButton.left);
                  _resumeNow();
                },
                onDoubleTap: () {
                  unawaited(HapticPatterns.rightClick(context));
                  _cubit.click(PointerButton.right);
                  _resumeNow();
                },
                onLongPressStart: (_) {
                  Haptics.selection(context);
                  _cubit.beginSelection();
                },
                onLongPressEnd: (_) {
                  Haptics.selection(context);
                  _cubit.endSelection();
                },
                child: Center(
                  child: UnaColumn(
                    gap: GapSize.sm,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        PhosphorIconsRegular.compass,
                        size: 48,
                        color: moving
                            ? theme.colorScheme.primary
                            : theme.colorScheme.mutedForeground,
                      ),
                      Text(
                        selecting ? l10n.gyroSelecting : l10n.gyroHint,
                        style: theme.textTheme.large,
                      ),
                      Text(
                        l10n.gyroClickHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        UnaRow(
          gap: GapSize.md,
          children: [
            Text(l10n.sensitivity, style: theme.textTheme.small),
            Expanded(
              child: UnaSlider(
                value: state.sensitivity,
                min: PointerState.minSensitivity,
                max: PointerState.maxSensitivity,
                onChanged: _cubit.setSensitivity,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
