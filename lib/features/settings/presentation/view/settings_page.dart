import 'dart:async';

import 'package:air_remote/core/haptics/crisp.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_sensitivity.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/features/settings/presentation/theme/app_theme_look.dart';
import 'package:air_remote/features/settings/presentation/theme/theme_picker_page.dart';
import 'package:air_remote/features/settings/presentation/view/settings_group.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Appearance, feedback, the mouse, which tabs to show, and reconnecting,
/// as grouped rows. Every change is saved right away.
class SettingsPage extends StatelessWidget {
  const new({super.key});

  static Route<void> route() =>
      UnaPageRoute<void>(builder: (_) => const SettingsPage());

  static const Map<RemoteMode, IconData> modeIcons = {
    RemoteMode.gamepad: PhosphorIconsRegular.gameController,
    RemoteMode.remote: PhosphorIconsRegular.television,
    RemoteMode.pointer: PhosphorIconsRegular.cursor,
    RemoteMode.keyboard: PhosphorIconsRegular.keyboard,
  };

  Future<void> _pickAppearance(BuildContext context, Appearance current) async {
    final l10n = context.l10n;
    final cubit = context.read<SettingsCubit>();
    final picked = await showUnaActionSheet<Appearance>(
      context: context,
      title: Text(l10n.appearance),
      actions: [
        for (final appearance in Appearance.values)
          UnaActionSheetAction(
            value: appearance,
            icon: PhosphorIcon(_appearanceIcon(appearance)),
            label: Text(_appearanceName(context, appearance)),
          ),
      ],
    );
    if (picked != null) cubit.setAppearance(picked);
  }

  static IconData _appearanceIcon(Appearance appearance) =>
      switch (appearance) {
        Appearance.system => PhosphorIconsRegular.deviceMobile,
        Appearance.light => PhosphorIconsRegular.sun,
        Appearance.dark => PhosphorIconsRegular.moon,
      };

  static String _appearanceName(BuildContext context, Appearance appearance) {
    final l10n = context.l10n;
    return switch (appearance) {
      Appearance.system => l10n.appearanceSystem,
      Appearance.light => l10n.appearanceLight,
      Appearance.dark => l10n.appearanceDark,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<SettingsCubit>();
    final settings = context.watch<SettingsCubit>().state.settings;

    final modeNames = {
      RemoteMode.gamepad: l10n.modeGamepad,
      RemoteMode.remote: l10n.modeRemote,
      RemoteMode.pointer: l10n.modePointer,
      RemoteMode.keyboard: l10n.modeKeyboard,
    };
    final onlyOneLeft = settings.visibleModes.length == 1;

    return UnaScaffold(
      appBar: UnaAppBar(title: Text(l10n.settingsTitle)),
      body: UnaPageContainer(
        scrollable: true,
        child: UnaColumn(
          gap: GapSize.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsGroup(
              title: l10n.appearance,
              children: [
                UnaListTile(
                  leading: UnaIconTile(
                    icon: PhosphorIcon(_appearanceIcon(settings.appearance)),
                  ),
                  title: Text(l10n.appearance),
                  value: Text(_appearanceName(context, settings.appearance)),
                  showChevron: true,
                  onTap: withTap(
                    context,
                    () => unawaited(
                      _pickAppearance(context, settings.appearance),
                    ),
                  ),
                ),
                UnaListTile(
                  leading: const UnaIconTile(
                    icon: PhosphorIcon(PhosphorIconsRegular.palette),
                  ),
                  title: Text(l10n.themeTitle),
                  value: Text(settings.theme.label),
                  showChevron: true,
                  onTap: withTap(
                    context,
                    () => Navigator.of(context).push(ThemePickerPage.route()),
                  ),
                ),
                SettingsSwitchTile(
                  icon: PhosphorIconsRegular.vibrate,
                  title: l10n.hapticsToggle,
                  subtitle: l10n.hapticsDescription,
                  value: settings.haptics,
                  onChanged: (value) => cubit.setHaptics(value: value),
                ),
              ],
            ),
            SettingsGroup(
              title: l10n.mouseSection,
              children: [
                SettingsSwitchTile(
                  icon: PhosphorIconsRegular.compass,
                  title: l10n.gyroToggle,
                  subtitle: l10n.gyroDescription,
                  value: settings.gyroEnabled,
                  onChanged: (value) => cubit.setGyroEnabled(value: value),
                ),
                UnaListTile(
                  leading: const UnaIconTile(
                    icon: PhosphorIcon(PhosphorIconsRegular.gauge),
                  ),
                  title: Text(l10n.sensitivity),
                  value: Text('${settings.sensitivity.toStringAsFixed(1)}×'),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: UnaSlider(
                    value: settings.sensitivity,
                    min: PointerSensitivity.min,
                    max: PointerSensitivity.max,
                    onChanged: cubit.setSensitivity,
                  ),
                ),
              ],
            ),
            SettingsGroup(
              title: l10n.tabsSection,
              footer: l10n.tabsDescription,
              children: [
                for (final mode in RemoteMode.values)
                  SettingsSwitchTile(
                    icon: modeIcons[mode]!,
                    title: modeNames[mode]!,
                    value: !settings.hiddenModes.contains(mode),
                    // The last tab that is shown stays.
                    enabled:
                        !(onlyOneLeft && !settings.hiddenModes.contains(mode)),
                    onChanged: (visible) =>
                        cubit.setModeVisible(mode, visible: visible),
                  ),
              ],
            ),
            SettingsGroup(
              title: l10n.connectionSection,
              children: [
                SettingsSwitchTile(
                  icon: PhosphorIconsRegular.arrowsClockwise,
                  title: l10n.autoReconnect,
                  subtitle: l10n.autoReconnectDescription,
                  value: settings.autoReconnect,
                  onChanged: (value) => cubit.setAutoReconnect(value: value),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
