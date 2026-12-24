import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class PairingPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scan = context.watch<HostScanCubit>().state;
    final connection = context.watch<ConnectionBloc>().state;

    return Center(
      child: UnaCard(
        style: const UnaCardTheme(width: 360),
        title: Text(l10n.pairingTitle),
        description: Text(l10n.pairingDescription),
        child: switch (scan) {
          HostScanInitial() || HostScanInProgress() => Text(l10n.scanning),
          HostScanFailure() => Text(l10n.scanFailed),
          HostScanSuccess(:final hosts) when hosts.isEmpty => Text(
            l10n.noHostsFound,
          ),
          HostScanSuccess(:final hosts) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final host in hosts)
                _HostRow(host: host, connection: connection),
            ],
          ),
        },
      ),
    );
  }
}

class _HostRow extends StatelessWidget {
  const new({required this.host, required this.connection});

  final HostDevice host;
  final ConnectionState connection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ConnectionBloc>();
    final isConnected =
        connection is ConnectionEstablished &&
        (connection as ConnectionEstablished).host == host;

    return Row(
      children: [
        Expanded(child: Text(host.name)),
        UnaButton(
          onPressed: () => isConnected
              ? bloc.add(const DisconnectionRequested())
              : bloc.add(ConnectionRequested(host)),
          child: Text(isConnected ? l10n.disconnect : l10n.connect),
        ),
      ],
    );
  }
}
