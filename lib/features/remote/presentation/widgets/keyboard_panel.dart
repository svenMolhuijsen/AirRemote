import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class KeyboardPanel extends StatefulWidget {
  const new({super.key});

  @override
  State<KeyboardPanel> createState() => _KeyboardPanelState();
}

class _KeyboardPanelState extends State<KeyboardPanel> {
  final _controller = TextEditingController();
  String _previous = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    context.read<KeyboardCubit>().onTextChanged(_previous, value);
    _previous = value;
  }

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
        UnaTextField(
          controller: _controller,
          placeholder: Text(l10n.keyboardPlaceholder),
          autocorrect: false,
          enableSuggestions: false,
          onChanged: _onChanged,
        ),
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
      ],
    );
  }
}
