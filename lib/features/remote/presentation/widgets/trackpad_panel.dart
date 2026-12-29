import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_buttons.dart';
import 'package:air_remote/features/remote/presentation/widgets/touch_surface.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class TrackpadPanel extends StatefulWidget {
  const new({super.key});

  @override
  State<TrackpadPanel> createState() => _TrackpadPanelState();
}

class _TrackpadPanelState extends State<TrackpadPanel> {
  /// Two-finger travel since the last scroll detent tick.
  double _scrollTravel = 0;

  void _scroll(Offset delta) {
    context.read<PointerCubit>().scrollBy(delta.dx, delta.dy);
    _scrollTravel += delta.distance;
    if (_scrollTravel >= HapticPatterns.scrollDetent) {
      _scrollTravel %= HapticPatterns.scrollDetent;
      Haptics.selection(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final cubit = context.read<PointerCubit>();

    return UnaColumn(
      gap: GapSize.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: TouchSurface(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Haptics.impact(context);
                cubit.click(PointerButton.left);
              },
              onScaleStart: (_) => _scrollTravel = 0,
              onScaleUpdate: (details) {
                final delta = details.focalPointDelta;
                if (details.pointerCount >= 2) {
                  _scroll(delta);
                } else {
                  cubit.dragBy(delta.dx, delta.dy);
                }
              },
              child: Center(
                child: Text(
                  context.l10n.trackpadHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.muted,
                ),
              ),
            ),
          ),
        ),
        const PointerButtons(),
      ],
    );
  }
}
