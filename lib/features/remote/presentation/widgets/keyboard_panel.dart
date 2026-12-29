import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/type_field.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class KeyboardPanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final cubit = context.read<KeyboardCubit>();
    final modifiers = context.watch<KeyboardCubit>().state;

    Widget key(String label, SpecialKey special) => UnaButton.outline(
      onPressed: () {
        Haptics.selection(context);
        cubit.pressKey(special);
      },
      child: Text(label),
    );

    Widget modifier(String label, KeyModifier value) {
      final on = modifiers.contains(value);
      return on
          ? UnaButton(
              onPressed: () {
                Haptics.selection(context);
                cubit.toggleModifier(value);
              },
              child: Text(label),
            )
          : UnaButton.outline(
              onPressed: () {
                Haptics.selection(context);
                cubit.toggleModifier(value);
              },
              child: Text(label),
            );
    }

    return UnaColumn(
      gap: GapSize.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.keyboardHint, style: theme.textTheme.muted),
        const TypeField(),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            modifier('Ctrl', KeyModifier.ctrl),
            modifier('Alt', KeyModifier.alt),
            modifier('Shift', KeyModifier.shift),
            modifier('Meta', KeyModifier.meta),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            key('Esc', SpecialKey.escape),
            key('Tab', SpecialKey.tab),
            key('Enter', SpecialKey.enter),
            key('⌫', SpecialKey.backspace),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            key('↑', SpecialKey.arrowUp),
            key('↓', SpecialKey.arrowDown),
            key('←', SpecialKey.arrowLeft),
            key('→', SpecialKey.arrowRight),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var n = 1; n <= 12; n++)
              key('F$n', SpecialKey.values[SpecialKey.f1.index + n - 1]),
          ],
        ),
      ],
    );
  }
}
