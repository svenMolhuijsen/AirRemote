import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_buttons.dart';
import 'package:air_remote/features/remote/presentation/widgets/touch_surface.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class TrackpadPanel extends StatelessWidget {
  const new({super.key});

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
              onTap: () => cubit.click(PointerButton.left),
              onScaleUpdate: (details) {
                final delta = details.focalPointDelta;
                if (details.pointerCount >= 2) {
                  cubit.scrollBy(delta.dx, delta.dy);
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
