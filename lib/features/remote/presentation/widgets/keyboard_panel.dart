import 'package:air_remote/features/remote/presentation/widgets/key_strip.dart';
import 'package:air_remote/features/remote/presentation/widgets/type_field.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Types with the phone's own full keyboard, which opens as soon as this
/// page is shown. The keys it lacks sit in a bar right on top of it; when
/// the keyboard is closed they are on the page instead.
class KeyboardPanel extends StatefulWidget {
  const new({super.key});

  @override
  State<KeyboardPanel> createState() => _KeyboardPanelState();
}

class _KeyboardPanelState extends State<KeyboardPanel>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The keyboard opening or closing changes the view's insets.
  @override
  void didChangeMetrics() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    // Read from the view: the scaffold takes the keyboard out of the
    // body's MediaQuery once it has made room for it.
    final keyboardOpen = View.of(context).viewInsets.bottom > 0;

    return UnaColumn(
      gap: GapSize.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.l10n.keyboardHint, style: theme.textTheme.muted),
        // The focus ring is drawn outside the field and the page clips at
        // its edges: leave room for the ring on both sides.
        Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.style.ringWidth),
          child: TypeField(
            autofocus: true,
            keyboardToolbarBuilder: (_) => const KeyboardToolbar(),
          ),
        ),
        if (!keyboardOpen) const KeyStrip(),
      ],
    );
  }
}
