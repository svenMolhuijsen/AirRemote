import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/host_icon.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/features/settings/presentation/view/settings_page.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The start page: devices the phone was connected to before on top, the
/// last one first, and new devices found nearby below them.
class ScanPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final scan = context.watch<HostScanCubit>().state;
    final failed = context.watch<ConnectionBloc>().state is ConnectionFailed;
    final last = context.select<SettingsCubit, HostDevice?>(
      (cubit) => cubit.state.settings.lastHost,
    );

    final hosts = scan is HostScanSuccess ? scan.hosts : const <HostDevice>[];
    final known =
        [
          for (final host in hosts)
            if (host.paired) host,
        ]..sort(
          (a, b) =>
              (b.address == last?.address ? 1 : 0) -
              (a.address == last?.address ? 1 : 0),
        );
    final fresh = [
      for (final host in hosts)
        if (!host.paired) host,
    ];

    Widget section(String title) => Text(title, style: theme.textTheme.large);

    return UnaScaffold(
      appBar: UnaAppBar(
        title: Text(l10n.pairingTitle),
        actions: [
          UnaIconButton.ghost(
            icon: const Icon(PhosphorIconsRegular.gear),
            semanticLabel: l10n.settingsTitle,
            onPressed: () => Navigator.of(context).push(SettingsPage.route()),
          ),
        ],
      ),
      body: UnaPageContainer(
        scrollable: true,
        child: UnaColumn(
          gap: GapSize.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.pairingDescription, style: theme.textTheme.muted),
            if (failed)
              Text(
                l10n.connectionFailed,
                style: theme.textTheme.small.copyWith(
                  color: theme.colorScheme.destructive,
                ),
              ),
            if (known.isNotEmpty) ...[
              section(l10n.knownDevices),
              for (final host in known)
                _HostCard(host: host, last: host.address == last?.address),
            ],
            section(l10n.newDevices),
            switch (scan) {
              HostScanInitial() ||
              HostScanInProgress() => _Scanning(label: l10n.scanning),
              HostScanFailure() => Text(l10n.scanFailed),
              HostScanSuccess() when fresh.isEmpty => Text(
                l10n.noHostsFound,
                style: theme.textTheme.muted,
              ),
              HostScanSuccess() => UnaColumn(
                gap: GapSize.sm,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final host in fresh) _HostCard(host: host)],
              ),
            },
            Text(l10n.scanHint, style: theme.textTheme.muted),
          ],
        ),
      ),
    );
  }
}

class _Scanning extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return UnaRow(
      gap: GapSize.sm,
      children: [
        const UnaSpinner(size: 16),
        Flexible(child: Text(label)),
      ],
    );
  }
}

class _HostCard extends StatelessWidget {
  const new({required this.host, this.last = false});

  final HostDevice host;

  /// The device the phone was connected to last.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UnaCard(
      leading: Icon(hostIcon(host)),
      title: Text(host.name),
      description: Text(last ? l10n.lastUsed : host.address),
      trailing: UnaButton(
        onPressed: () {
          Haptics.impact(context);
          context.read<ConnectionBloc>().add(ConnectionRequested(host));
        },
        child: Text(l10n.connect),
      ),
    );
  }
}
