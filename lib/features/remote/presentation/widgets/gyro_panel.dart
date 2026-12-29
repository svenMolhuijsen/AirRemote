import 'dart:async';

import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/touch_surface.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Moves the pointer with the phone while this panel is shown. The whole
/// surface clicks: tap for left, long press for right. The pointer holds
/// still while a finger is down.
class GyroPanel extends StatefulWidget {
  const new({super.key});

  @override
  State<GyroPanel> createState() => _GyroPanelState();
}

class _GyroPanelState extends State<GyroPanel> {
  late final PointerCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<PointerCubit>();
    unawaited(_cubit.startGyro());
  }

  @override
  void dispose() {
    unawaited(_cubit.stopGyro());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final state = context.watch<PointerCubit>().state;
    final moving = state.gyroActive && !state.gyroPaused;

    return UnaColumn(
      gap: GapSize.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: TouchSurface(
            child: Listener(
              onPointerDown: (_) => _cubit.pauseGyro(),
              onPointerUp: (_) => _cubit.resumeGyro(),
              onPointerCancel: (_) => _cubit.resumeGyro(),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Haptics.impact(context);
                  _cubit.click(PointerButton.left);
                },
                onLongPress: () {
                  unawaited(HapticPatterns.rightClick(context));
                  _cubit.click(PointerButton.right);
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
                      Text(l10n.gyroHint, style: theme.textTheme.large),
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
                min: 0.1,
                max: 1,
                onChanged: _cubit.setSensitivity,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
