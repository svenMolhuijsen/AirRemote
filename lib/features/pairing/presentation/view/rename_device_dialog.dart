import 'package:air_remote/core/haptics/crisp.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Asks for a new name for a device; pops with it, or with nothing.
class RenameDeviceDialog extends StatefulWidget {
  const new({required this.name, super.key});

  final String name;

  @override
  State<RenameDeviceDialog> createState() => _RenameDeviceDialogState();
}

class _RenameDeviceDialogState extends State<RenameDeviceDialog> {
  late final _controller = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UnaDialog(
      title: Text(l10n.renameDevice),
      actions: [
        UnaButton.outline(
          onPressed: withTap(context, () => Navigator.of(context).pop()),
          child: Text(l10n.cancel),
        ),
        UnaButton(onPressed: withTap(context, _save), child: Text(l10n.save)),
      ],
      child: UnaTextField(
        controller: _controller,
        autofocus: true,
        onSubmitted: (_) => _save(),
      ),
    );
  }
}
