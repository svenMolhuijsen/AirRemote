import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The keys a phone keyboard lacks, in two rows that scroll sideways:
/// the modifiers (lit while they stick), Esc, Tab, Enter, Backspace and the
/// arrows, and F1 to F12. With [onHide] the first key closes the keyboard.
class KeyStrip extends StatelessWidget {
  const new({this.onHide, super.key});

  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<KeyboardCubit>();
    final held = context.watch<KeyboardCubit>().state;

    Widget key(Widget label, VoidCallback onPressed, {bool lit = false}) {
      void press() {
        Haptics.selection(context);
        onPressed();
      }

      return lit
          ? UnaButton(size: UnaButtonSize.sm, onPressed: press, child: label)
          : UnaButton.outline(
              size: UnaButtonSize.sm,
              onPressed: press,
              child: label,
            );
    }

    Widget special(String label, SpecialKey special) =>
        key(Text(label), () => cubit.pressKey(special));

    Widget modifier(String label, KeyModifier value) => key(
      Text(label),
      () => cubit.toggleModifier(value),
      lit: held.contains(value),
    );

    Widget row(List<Widget> keys) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(spacing: 6, children: keys),
    );

    final onHide = this.onHide;
    return UnaColumn(
      gap: GapSize.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row([
          if (onHide != null)
            key(const Icon(PhosphorIconsRegular.caretDown), onHide),
          modifier('Ctrl', KeyModifier.ctrl),
          modifier('Alt', KeyModifier.alt),
          modifier('Shift', KeyModifier.shift),
          modifier('Meta', KeyModifier.meta),
          special('Esc', SpecialKey.escape),
          special('Tab', SpecialKey.tab),
          special('Enter', SpecialKey.enter),
          special('⌫', SpecialKey.backspace),
          special('↑', SpecialKey.arrowUp),
          special('↓', SpecialKey.arrowDown),
          special('←', SpecialKey.arrowLeft),
          special('→', SpecialKey.arrowRight),
        ]),
        row([
          for (var n = 1; n <= 12; n++)
            special('F$n', SpecialKey.values[SpecialKey.f1.index + n - 1]),
        ]),
      ],
    );
  }
}

/// [KeyStrip] on a bar that sits right on top of the phone's keyboard.
class KeyboardToolbar extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.background,
        border: Border(top: BorderSide(color: scheme.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: KeyStrip(
          onHide: () => FocusManager.instance.primaryFocus?.unfocus(),
        ),
      ),
    );
  }
}
