import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/host_icon.dart';
import 'package:air_remote/features/pairing/presentation/view/paired_laptops_page.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class ScanPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final scan = context.watch<HostScanCubit>().state;
    final failed = context.watch<ConnectionBloc>().state is ConnectionFailed;

    return UnaScaffold(
      appBar: UnaAppBar(
        title: Text(l10n.pairingTitle),
        actions: [
          UnaIconButton.ghost(
            icon: const Icon(PhosphorIconsRegular.laptop),
            semanticLabel: l10n.laptopsTitle,
            onPressed: () =>
                Navigator.of(context).push(PairedLaptopsPage.route()),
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
            switch (scan) {
              HostScanInitial() ||
              HostScanInProgress() => _Scanning(label: l10n.scanning),
              HostScanFailure() => Text(l10n.scanFailed),
              HostScanSuccess(:final hosts) when hosts.isEmpty => Text(
                l10n.noHostsFound,
              ),
              HostScanSuccess(:final hosts) => UnaColumn(
                gap: GapSize.sm,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final host in hosts) _HostCard(host: host)],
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
  const new({required this.host});

  final HostDevice host;

  @override
  Widget build(BuildContext context) {
    return UnaCard(
      leading: Icon(hostIcon(host)),
      title: Text(host.name),
      description: Text(host.address),
      trailing: UnaButton(
        onPressed: () {
          Haptics.impact(context);
          context.read<ConnectionBloc>().add(ConnectionRequested(host));
        },
        child: Text(context.l10n.connect),
      ),
    );
  }
}
