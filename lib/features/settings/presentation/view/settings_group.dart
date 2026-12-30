import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A titled group of settings rows on one card, with an optional
/// explanation under it.
class SettingsGroup extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.footer,
    super.key,
  });

  final String title;
  final List<Widget> children;

  /// A muted line under the card.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaColumn(
      gap: GapSize.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 8),
          child: Text(title, style: theme.textTheme.small),
        ),
        UnaCard(
          style: const UnaCardTheme(padding: EdgeInsets.all(8)),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
        if (footer case final footer?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(footer, style: theme.textTheme.muted),
          ),
      ],
    );
  }
}

/// A settings row with a switch behind it. Tapping the row flips it too.
class SettingsSwitchTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.enabled = true,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// False for a switch that may not change now, such as the last tab.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return UnaListTile(
      leading: UnaIconTile(icon: PhosphorIcon(icon)),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      subtitleMaxLines: 2,
      enabled: enabled,
      // A tap anywhere on the row ticks like the switch itself.
      onTap: () {
        Haptics.selection(context);
        onChanged(!value);
      },
      trailing: UnaSwitch(value: value, enabled: enabled, onChanged: onChanged),
    );
  }
}
