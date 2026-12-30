import 'package:air_remote/features/remote/presentation/cubit/seek_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Shown while a seek key is held: how long to keep holding to skip, with
/// a bar that fills over [SeekCubit.holdToSkip], and then that it skipped.
class SeekBanner extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);

    return BlocConsumer<SeekCubit, SeekState>(
      listenWhen: (previous, current) => !previous.skipped && current.skipped,
      listener: (context, _) => Haptics.impact(context),
      builder: (context, state) {
        final direction = state.direction;
        final Widget banner;
        if (direction == null) {
          banner = const SizedBox.shrink(key: ValueKey('none'));
        } else {
          final forward = direction == SeekDirection.forward;
          banner = UnaCard(
            key: ValueKey(direction),
            leading: Icon(
              state.skipped
                  ? PhosphorIconsBold.check
                  : forward
                  ? PhosphorIconsFill.fastForward
                  : PhosphorIconsFill.rewind,
            ),
            title: Text(
              state.skipped
                  ? (forward ? l10n.seekNext : l10n.seekPrevious)
                  : (forward ? l10n.seekHoldNext : l10n.seekHoldPrevious),
            ),
            child: state.skipped
                ? null
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: SeekCubit.holdToSkip,
                    builder: (context, value, _) =>
                        UnaProgressBar(value: value),
                  ),
          );
        }
        return AnimatedSwitcher(duration: theme.motion.normal, child: banner);
      },
    );
  }
}
