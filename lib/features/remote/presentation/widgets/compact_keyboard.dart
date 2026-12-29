import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/type_field.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// A small keyboard for the mouse: a field that opens the phone's keyboard
/// and a row of the keys a phone keyboard lacks.
class CompactKeyboard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<KeyboardCubit>();

    Widget key(String label, SpecialKey special) => Expanded(
      child: UnaButton.outline(
        size: UnaButtonSize.sm,
        expands: true,
        onPressed: () {
          Haptics.selection(context);
          cubit.pressKey(special);
        },
        child: Text(label),
      ),
    );

    return UnaColumn(
      gap: GapSize.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TypeField(autofocus: true),
        // Taps on these keys count as taps on the field above, so the
        // phone's keyboard stays open.
        TextFieldTapRegion(
          child: UnaRow(
            gap: GapSize.sm,
            children: [
              key('Esc', SpecialKey.escape),
              key('Tab', SpecialKey.tab),
              key('Enter', SpecialKey.enter),
              key('⌫', SpecialKey.backspace),
            ],
          ),
        ),
      ],
    );
  }
}
