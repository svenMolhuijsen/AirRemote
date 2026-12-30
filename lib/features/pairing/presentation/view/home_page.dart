import 'package:air_remote/core/haptics/crisp.dart';
import 'package:air_remote/core/ui/appear.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/add_device_tile.dart';
import 'package:air_remote/features/pairing/presentation/view/device_tile.dart';
import 'package:air_remote/features/pairing/presentation/view/scan_page.dart';
import 'package:air_remote/features/settings/presentation/view/settings_page.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The start page: the devices the phone was connected to before, as
/// tiles, the last used first. A tap connects; a long press renames or
/// removes. New devices are found from the Add tile after them.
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
    final timedOut = connection is ConnectionFailed && connection.timedOut;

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
                  timedOut ? l10n.connectionTimedOut : l10n.connectionFailed,
                  style: theme.textTheme.small.copyWith(
                    color: theme.colorScheme.destructive,
                  ),
                ),
              ),
            Text(l10n.knownDevices, style: theme.textTheme.large),
            if (known.loaded && known.devices.isEmpty)
              Text(l10n.noKnownDevices, style: theme.textTheme.muted),
            // The Add tile is always there: it is the way to new devices.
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
                    child: DeviceTile(
                      device: device,
                      last: device == known.last,
                    ),
                  ),
                Appear(
                  key: const ValueKey('add'),
                  index: known.devices.length,
                  child: AddDeviceTile(onTap: findDevices),
                ),
              ],
            ),
            if (known.devices.isNotEmpty)
              Text(
                l10n.homeHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.muted,
              ),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          l10n.madeInEurope,
          textAlign: TextAlign.center,
          style: theme.textTheme.muted,
        ),
      ),
    );
  }
}
