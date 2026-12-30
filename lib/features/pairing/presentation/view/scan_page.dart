import 'dart:async';

import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/host_icon.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Looks for laptops and TVs nearby while it is open. A device that is
/// already paired connects without a code.
class ScanPage extends StatefulWidget {
  const new({super.key});

  static Route<void> route() =>
      UnaPageRoute<void>(builder: (_) => const ScanPage());

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  late final HostScanCubit _scan;

  @override
  void initState() {
    super.initState();
    _scan = context.read<HostScanCubit>();
    unawaited(_scan.startScan());
  }

  @override
  void dispose() {
    unawaited(_scan.stopScan());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final scan = context.watch<HostScanCubit>().state;

    return UnaScaffold(
      appBar: UnaAppBar(title: Text(l10n.pairingTitle)),
      body: UnaPageContainer(
        scrollable: true,
        child: UnaColumn(
          gap: GapSize.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.pairingDescription, style: theme.textTheme.muted),
            switch (scan) {
              // Discovery keeps running while this page is open, so an empty
              // list only means nothing has turned up yet.
              HostScanInitial() ||
              HostScanInProgress() => _Scanning(label: l10n.scanning),
              HostScanSuccess(:final hosts) when hosts.isEmpty => _Scanning(
                label: l10n.scanning,
              ),
              HostScanFailure() => Text(l10n.scanFailed),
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
    final l10n = context.l10n;
    return UnaCard(
      leading: Icon(hostIcon(host)),
      title: Text(host.name),
      description: Text(host.paired ? l10n.paired : host.address),
      trailing: UnaButton(
        onPressed: () {
          Haptics.impact(context);
          final connection = context.read<ConnectionBloc>();
          // Back to the start page, which follows the connection.
          Navigator.of(context).pop();
          connection.add(ConnectionRequested(host));
        },
        child: Text(l10n.connect),
      ),
    );
  }
}
