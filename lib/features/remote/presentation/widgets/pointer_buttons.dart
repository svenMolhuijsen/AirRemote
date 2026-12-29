import 'dart:async';

import 'package:air_remote/core/haptics/haptic_patterns.dart';

import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class PointerButtons extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<PointerCubit>();
    return UnaRow(
      gap: GapSize.sm,
      children: [
        Expanded(
          child: UnaButton.outline(
            expands: true,
            onPressed: () {
              Haptics.impact(context);
              cubit.click(PointerButton.left);
            },
            child: Text(l10n.leftClick),
          ),
        ),
        Expanded(
          child: UnaButton.outline(
            expands: true,
            onPressed: () {
              unawaited(HapticPatterns.rightClick(context));
              cubit.click(PointerButton.right);
            },
            child: Text(l10n.rightClick),
          ),
        ),
      ],
    );
  }
}
