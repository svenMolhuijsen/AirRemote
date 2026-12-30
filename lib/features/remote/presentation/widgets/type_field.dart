import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// A text field whose edits are typed on the laptop as they happen.
class TypeField extends StatefulWidget {
  const new({this.autofocus = false, this.keyboardToolbarBuilder, super.key});

  final bool autofocus;

  /// Builds a bar shown right above the phone's keyboard.
  final WidgetBuilder? keyboardToolbarBuilder;

  @override
  State<TypeField> createState() => _TypeFieldState();
}

class _TypeFieldState extends State<TypeField> {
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
    return UnaTextField(
      controller: _controller,
      autofocus: widget.autofocus,
      keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
      placeholder: Text(context.l10n.keyboardPlaceholder),
      autocorrect: false,
      enableSuggestions: false,
      onChanged: _onChanged,
      // The keyboard's own Enter (✓) is Enter on the host too.
      onSubmitted: (_) =>
          context.read<KeyboardCubit>().pressKey(SpecialKey.enter),
    );
  }
}
