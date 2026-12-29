import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/key_cap.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// A full laptop keyboard: Esc, F1 to F12 and Delete above the number row,
/// then the letters, the modifiers, the space bar and the arrows. Each key
/// goes to the laptop as a key stroke; Ctrl, Alt, Shift and Meta stick for
/// the next key, so Ctrl then C is Ctrl+C.
///
/// Like the controller it is drawn a quarter turn clockwise, so it is used
/// with the phone held sideways while nothing else on the screen moves.
class KeyboardPanel extends StatelessWidget {
  const new({super.key});

  /// The width of a normal key; every row is fifteen of them wide.
  static const unit = 64.0;
  static const gap = 6.0;

  /// What Shift turns a key into on a US layout, for the key labels.
  static const shifted = {
    '`': '~',
    '1': '!',
    '2': '@',
    '3': '#',
    '4': r'$',
    '5': '%',
    '6': '^',
    '7': '&',
    '8': '*',
    '9': '(',
    '0': ')',
    '-': '_',
    '=': '+',
    '[': '{',
    ']': '}',
    r'\': '|',
    ';': ':',
    "'": '"',
    ',': '<',
    '.': '>',
    '/': '?',
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<KeyboardCubit>();
    final held = context.watch<KeyboardCubit>().state;
    final shift = held.contains(KeyModifier.shift);

    double width(double units) => units * unit + (units - 1) * gap;

    Widget char(String c, {double units = 1}) {
      final label = shift ? (shifted[c] ?? c.toUpperCase()) : c;
      return KeyCap(
        width: width(units),
        height: unit,
        label: Text(label),
        onPressed: () => cubit.typeCharacter(c),
      );
    }

    Widget special(Widget label, SpecialKey key, {double units = 1}) => KeyCap(
      width: width(units),
      height: unit,
      label: label,
      onPressed: () => cubit.pressKey(key),
    );

    Widget modifier(String label, KeyModifier value, {double units = 1}) =>
        KeyCap(
          width: width(units),
          height: unit,
          active: held.contains(value),
          label: Text(label),
          onPressed: () => cubit.toggleModifier(value),
        );

    Widget row(List<Widget> keys) =>
        Row(mainAxisSize: MainAxisSize.min, spacing: gap, children: keys);

    Iterable<Widget> chars(String keys) => keys.split('').map(char);

    final keyboard = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        row([
          special(const Text('Esc'), SpecialKey.escape, units: 1.5),
          for (var n = 1; n <= 12; n++)
            special(
              Text('F$n'),
              SpecialKey.values[SpecialKey.f1.index + n - 1],
            ),
          special(const Text('Del'), SpecialKey.delete, units: 1.5),
        ]),
        row([
          ...chars('`1234567890-='),
          special(
            const Icon(PhosphorIconsRegular.backspace),
            SpecialKey.backspace,
            units: 2,
          ),
        ]),
        row([
          special(const Text('Tab'), SpecialKey.tab, units: 1.5),
          ...chars('qwertyuiop[]'),
          char(r'\', units: 1.5),
        ]),
        row([
          SizedBox(width: width(1.75)),
          ...chars("asdfghjkl;'"),
          special(const Text('Enter'), SpecialKey.enter, units: 2.25),
        ]),
        row([
          modifier('Shift', KeyModifier.shift, units: 2.25),
          ...chars('zxcvbnm,./'),
          modifier('Shift', KeyModifier.shift, units: 2.75),
        ]),
        row([
          modifier('Ctrl', KeyModifier.ctrl, units: 1.5),
          modifier('Meta', KeyModifier.meta, units: 1.25),
          modifier('Alt', KeyModifier.alt, units: 1.25),
          char(' ', units: 7),
          special(
            const Icon(PhosphorIconsBold.caretLeft),
            SpecialKey.arrowLeft,
          ),
          special(const Icon(PhosphorIconsBold.caretUp), SpecialKey.arrowUp),
          special(
            const Icon(PhosphorIconsBold.caretDown),
            SpecialKey.arrowDown,
          ),
          special(
            const Icon(PhosphorIconsBold.caretRight),
            SpecialKey.arrowRight,
          ),
        ]),
      ],
    );

    // Turned a quarter, then scaled to fill the panel without overflowing.
    return RotatedBox(
      quarterTurns: 1,
      child: FittedBox(
        child: Padding(padding: const EdgeInsets.all(8), child: keyboard),
      ),
    );
  }
}
