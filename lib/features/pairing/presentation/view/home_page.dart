import 'dart:async';

import 'package:air_remote/core/haptics/crisp.dart';
import 'package:air_remote/core/ui/appear.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/host_icon.dart';
import 'package:air_remote/features/pairing/presentation/view/scan_page.dart';
import 'package:air_remote/features/settings/presentation/view/settings_page.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The start page: the devices the phone was connected to before, as
/// tiles, the last used first. A tap connects; a long press renames or
/// removes. New devices are found from the button at the bottom.
class HomePage extends StatelessWidget {
  const new({super.key});

  /// The tiles per row.
  static const columns = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final known = context.watch<KnownDevicesCubit>().state;
    final connection = context.watch<ConnectionBloc>().state;
    final failed = connection is ConnectionFailed;
    final needsHelp = connection is ConnectionFailed && connection.needsHelp;

    void findDevices() => Navigator.of(context).push(ScanPage.route());

    return UnaScaffold(
      appBar: UnaAppBar(
        title: const Text('AirRemote'),
        actions: [
          UnaIconButton.ghost(
            icon: const Icon(PhosphorIconsRegular.gear),
            semanticLabel: l10n.settingsTitle,
            onPressed: withTap(
              context,
              () => Navigator.of(context).push(SettingsPage.route()),
            ),
          ),
        ],
      ),
      body: UnaPageContainer(
        scrollable: true,
        child: UnaColumn(
          gap: GapSize.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (connection is ConnectionLost)
              Appear(
                child: UnaAlert(
                  variant: UnaAlertVariant.warning,
                  title: Text(l10n.connectionLostTitle(connection.host.name)),
                  description: Text(l10n.connectionLostBody),
                ),
              )
            else if (needsHelp)
              Appear(
                child: UnaAlert(
                  variant: UnaAlertVariant.warning,
                  title: Text(l10n.bluetoothHelpTitle),
                  description: Text(l10n.bluetoothHelpBody),
                  bottom: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: UnaButton.outline(
                      leading: const Icon(PhosphorIconsRegular.bluetooth),
                      onPressed: withTap(
                        context,
                        () => context.read<ConnectionBloc>().add(
                          const BluetoothSettingsRequested(),
                        ),
                      ),
                      child: Text(l10n.openBluetoothSettings),
                    ),
                  ),
                ),
              )
            else if (failed)
              Appear(
                child: Text(
                  l10n.connectionFailed,
                  style: theme.textTheme.small.copyWith(
                    color: theme.colorScheme.destructive,
                  ),
                ),
              ),
            Text(l10n.knownDevices, style: theme.textTheme.large),
            if (known.loaded && known.devices.isEmpty)
              Text(l10n.noKnownDevices, style: theme.textTheme.muted)
            else ...[
              GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  // The tiles arrive one after another.
                  for (final (i, device) in known.devices.indexed)
                    Appear(
                      key: ValueKey(device.host.address),
                      index: i,
                      child: _DeviceTile(
                        device: device,
                        last: device == known.last,
                      ),
                    ),
                  Appear(
                    key: const ValueKey('add'),
                    index: known.devices.length,
                    child: _AddTile(onTap: findDevices),
                  ),
                ],
              ),
              Text(
                l10n.homeHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.muted,
              ),
            ],
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.all(16),
        child: UnaButton(
          expands: true,
          leading: const Icon(PhosphorIconsRegular.magnifyingGlass),
          onPressed: withTap(context, findDevices),
          child: Text(l10n.findDevices),
        ),
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const new({required this.device, required this.last});

  final KnownDevice device;

  /// The device used last, which is marked.
  final bool last;

  Future<void> _manage(BuildContext context) async {
    final l10n = context.l10n;
    final devices = context.read<KnownDevicesCubit>();
    Haptics.impact(context, HapticImpact.medium);
    final action = await showUnaActionSheet<_TileAction>(
      context: context,
      title: Text(device.name),
      actions: [
        UnaActionSheetAction(
          value: _TileAction.rename,
          icon: const PhosphorIcon(PhosphorIconsRegular.pencilSimple),
          label: Text(l10n.renameDevice),
        ),
        UnaActionSheetAction(
          value: _TileAction.remove,
          destructive: true,
          icon: const PhosphorIcon(PhosphorIconsRegular.trash),
          label: Text(l10n.removeDevice),
        ),
      ],
    );
    if (!context.mounted) return;
    switch (action) {
      case _TileAction.rename:
        final label = await showUnaDialog<String>(
          context: context,
          builder: (_) => _RenameDialog(name: device.name),
        );
        if (label != null) devices.rename(device.host.address, label);
      case _TileAction.remove:
        devices.remove(device.host.address);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final kind = switch (device.host.kind) {
      HostKind.computer => l10n.kindComputer,
      HostKind.tv => l10n.kindTv,
      HostKind.phone => l10n.kindPhone,
    };

    return GestureDetector(
      onLongPress: () => unawaited(_manage(context)),
      child: UnaCard(
        selected: last,
        semanticLabel: device.name,
        onTap: () {
          Haptics.impact(context);
          context.read<ConnectionBloc>().add(ConnectionRequested(device.host));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            UnaIconTile(
              size: 48,
              iconSize: 26,
              icon: PhosphorIcon(hostIcon(device.host)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.large,
                ),
                Text(last ? l10n.lastUsed : kind, style: theme.textTheme.muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _TileAction { rename, remove }

class _AddTile extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: theme.radius,
          border: Border.all(color: theme.colorScheme.border),
        ),
        child: Center(
          child: UnaRow(
            gap: GapSize.sm,
            mainAxisSize: MainAxisSize.min,
            children: [
              UnaIconTile(
                size: 32,
                iconSize: 18,
                backgroundColor: theme.colorScheme.muted,
                foregroundColor: theme.colorScheme.mutedForeground,
                borderRadius: theme.radii.full,
                icon: const PhosphorIcon(PhosphorIconsRegular.plus),
              ),
              Text(context.l10n.addDevice, style: theme.textTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const new({required this.name});

  final String name;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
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
