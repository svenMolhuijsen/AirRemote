import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Appearance, feedback, the mouse, which tabs to show, and reconnecting.
/// Every change is saved right away.
class SettingsPage extends StatelessWidget {
  const new({super.key});

  static Route<void> route() =>
      UnaPageRoute<void>(builder: (_) => const SettingsPage());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final cubit = context.read<SettingsCubit>();
    final settings = context.watch<SettingsCubit>().state.settings;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(title, style: theme.textTheme.large),
    );

    Widget toggle({
      required String label,
      required bool value,
      required ValueChanged<bool> onChanged,
      String? description,
      bool enabled = true,
    }) => UnaSwitch(
      value: value,
      enabled: enabled,
      onChanged: onChanged,
      controlAffinity: ControlAffinity.trailing,
      label: Text(label),
      description: description == null ? null : Text(description),
    );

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
            section(l10n.appearance),
            Semantics(
              label: l10n.appearance,
              container: true,
              child: UnaSegmentedControl<Appearance>(
                expands: true,
                value: settings.appearance,
                onChanged: cubit.setAppearance,
                segments: [
                  UnaSegment(
                    value: Appearance.system,
                    icon: const PhosphorIcon(PhosphorIconsRegular.deviceMobile),
                    label: Text(l10n.appearanceSystem),
                  ),
                  UnaSegment(
                    value: Appearance.light,
                    icon: const PhosphorIcon(PhosphorIconsRegular.sun),
                    label: Text(l10n.appearanceLight),
                  ),
                  UnaSegment(
                    value: Appearance.dark,
                    icon: const PhosphorIcon(PhosphorIconsRegular.moon),
                    label: Text(l10n.appearanceDark),
                  ),
                ],
              ),
            ),
            toggle(
              label: l10n.hapticsToggle,
              description: l10n.hapticsDescription,
              value: settings.haptics,
              onChanged: (value) => cubit.setHaptics(value: value),
            ),
            section(l10n.mouseSection),
            toggle(
              label: l10n.gyroToggle,
              description: l10n.gyroDescription,
              value: settings.gyroEnabled,
              onChanged: (value) => cubit.setGyroEnabled(value: value),
            ),
            UnaRow(
              gap: GapSize.md,
              children: [
                Text(l10n.sensitivity),
                Expanded(
                  child: UnaSlider(
                    value: settings.sensitivity,
                    min: PointerState.minSensitivity,
                    max: PointerState.maxSensitivity,
                    onChanged: cubit.setSensitivity,
                  ),
                ),
              ],
            ),
            section(l10n.tabsSection),
            Text(l10n.tabsDescription, style: theme.textTheme.muted),
            for (final mode in RemoteMode.values)
              toggle(
                label: modeNames[mode]!,
                value: !settings.hiddenModes.contains(mode),
                // The last tab that is shown stays.
                enabled: !(onlyOneLeft && !settings.hiddenModes.contains(mode)),
                onChanged: (visible) =>
                    cubit.setModeVisible(mode, visible: visible),
              ),
            section(l10n.connectionSection),
            toggle(
              label: l10n.autoReconnect,
              description: l10n.autoReconnectDescription,
              value: settings.autoReconnect,
              onChanged: (value) => cubit.setAutoReconnect(value: value),
            ),
          ],
        ),
      ),
    );
  }
}
