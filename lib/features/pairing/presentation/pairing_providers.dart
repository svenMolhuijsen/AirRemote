import 'dart:async';

import 'package:air_remote/features/pairing/domain/repositories/known_devices_repository.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';
import 'package:air_remote/features/pairing/domain/usecases/confirm_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/describe_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/disconnect_from_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/load_known_devices.dart';
import 'package:air_remote/features/pairing/domain/usecases/make_phone_visible.dart';
import 'package:air_remote/features/pairing/domain/usecases/open_bluetooth_settings.dart';
import 'package:air_remote/features/pairing/domain/usecases/request_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/save_known_devices.dart';
import 'package:air_remote/features/pairing/domain/usecases/scan_for_hosts.dart';
import 'package:air_remote/features/pairing/domain/usecases/watch_dropped_connections.dart';
import 'package:air_remote/features/pairing/domain/usecases/watch_incoming_connections.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:air_remote/features/pairing/presentation/cubit/visibility_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The pairing feature's cubits and bloc, built from the repositories
/// above it: finding devices, the saved devices, the connection and the
/// phone's visibility.
class PairingProviders extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pairing = context.read<PairingRepository>();
    final known = context.read<KnownDevicesRepository>();
    return MultiBlocProvider(
      providers: [
        // Scans only while the scan page is open.
        BlocProvider(
          create: (_) => HostScanCubit(scanForHosts: ScanForHosts(pairing)),
        ),
        BlocProvider(
          create: (_) {
            final cubit = KnownDevicesCubit(
              loadKnownDevices: LoadKnownDevices(known),
              saveKnownDevices: SaveKnownDevices(known),
            );
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider(
          create: (_) => ConnectionBloc(
            requestPairing: RequestPairing(pairing),
            confirmPairing: ConfirmPairing(pairing),
            describeHost: DescribeHost(pairing),
            disconnectFromHost: DisconnectFromHost(pairing),
            openBluetoothSettings: OpenBluetoothSettings(pairing),
            watchIncomingConnections: WatchIncomingConnections(pairing),
            watchDroppedConnections: WatchDroppedConnections(pairing),
          )..add(const IncomingConnectionsWatched()),
        ),
        BlocProvider(
          create: (_) =>
              VisibilityCubit(makePhoneVisible: MakePhoneVisible(pairing)),
        ),
      ],
      child: child,
    );
  }
}
