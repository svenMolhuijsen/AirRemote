import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_buttons.dart';
import 'package:air_remote/features/remote/presentation/widgets/touch_surface.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class GyroPanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final state = context.watch<PointerCubit>().state;
    final cubit = context.read<PointerCubit>();

    return UnaColumn(
      gap: GapSize.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: TouchSurface(
            child: Center(
              child: UnaColumn(
                gap: GapSize.sm,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    PhosphorIconsRegular.compass,
                    size: 48,
                    color: state.gyroActive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.mutedForeground,
                  ),
                  Text(l10n.gyroHint, style: theme.textTheme.large),
                  Text(l10n.gyroHoldHint, style: theme.textTheme.muted),
                ],
              ),
            ),
          ),
        ),
        const PointerButtons(),
        // Down and up events matter here, a tap callback is not enough.
        Listener(
          onPointerDown: (_) => cubit.startGyro(),
          onPointerUp: (_) => cubit.stopGyro(),
          onPointerCancel: (_) => cubit.stopGyro(),
          child: UnaButton(
            expands: true,
            size: UnaButtonSize.lg,
            onPressed: () {},
            child: Text(l10n.holdToMove),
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
                onChanged: cubit.setSensitivity,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
