import 'dart:async';

import 'package:air_remote/core/flavor.dart';
import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/datasources/fake_bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/repositories/pairing_repository_impl.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';
import 'package:air_remote/features/pairing/domain/usecases/connect_to_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/disconnect_from_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/scan_for_hosts.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/pairing_page.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class App extends StatelessWidget {
  const new({required this.config, this.pairingRepository, super.key});

  final AppConfig config;

  /// Overrides the repository, mainly for tests.
  final PairingRepository? pairingRepository;

  @override
  Widget build(BuildContext context) {
    // TODO(airremote): swap in a real BluetoothDataSource for non-dev flavors.
    final BluetoothDataSource dataSource = FakeBluetoothDataSource();
    final repository = pairingRepository ?? PairingRepositoryImpl(dataSource);

    return RepositoryProvider<PairingRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) {
              final cubit = HostScanCubit(
                scanForHosts: ScanForHosts(repository),
              );
              unawaited(cubit.startScan());
              return cubit;
            },
          ),
          BlocProvider(
            create: (_) => ConnectionBloc(
              connectToHost: ConnectToHost(repository),
              disconnectFromHost: DisconnectFromHost(repository),
            ),
          ),
        ],
        child: UnaApp(
          title: config.appName,
          theme: UnaThemeData(),
          darkTheme: UnaThemeData(brightness: Brightness.dark),
          themeMode: UnaThemeMode.system,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PairingPage(),
        ),
      ),
    );
  }
}
