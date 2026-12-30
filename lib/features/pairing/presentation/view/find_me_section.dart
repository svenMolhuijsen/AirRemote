import 'dart:async';

import 'package:air_remote/features/pairing/presentation/cubit/visibility_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The other way round: instead of the phone finding a laptop, the laptop
/// finds the phone. A button makes the phone visible for two minutes,
/// after a small system dialog, and a countdown shows how long is left.
class FindMeSection extends StatelessWidget {
  const new({super.key});

  static String _clock(Duration left) =>
      '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final state = context.watch<VisibilityCubit>().state;

    if (state.visible) {
      return UnaAlert(
        variant: UnaAlertVariant.info,
        icon: const Icon(PhosphorIconsRegular.broadcast),
        title: Text(l10n.visibleAs(state.name!, _clock(state.left))),
        description: Text(l10n.visibleHint),
      );
    }
    return UnaColumn(
      gap: GapSize.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UnaButton.outline(
          leading: const Icon(PhosphorIconsRegular.broadcast),
          onPressed: () {
            Haptics.impact(context);
            unawaited(context.read<VisibilityCubit>().makeVisible());
          },
          child: Text(l10n.findMe),
        ),
        if (state.refused)
          Text(
            l10n.visibleRefused,
            style: theme.textTheme.small.copyWith(
              color: theme.colorScheme.destructive,
            ),
          ),
      ],
    );
  }
}
