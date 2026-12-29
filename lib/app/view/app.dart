import 'dart:async';

import 'package:air_remote/app/view/home_gate.dart';
import 'package:air_remote/core/flavor.dart';
import 'package:air_remote/core/hid/hid_channel.dart';
import 'package:air_remote/features/pairing/data/datasources/fake_bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/datasources/platform_bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/repositories/pairing_repository_impl.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';
import 'package:air_remote/features/pairing/domain/usecases/confirm_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/disconnect_from_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/get_paired_hosts.dart';
import 'package:air_remote/features/pairing/domain/usecases/request_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/scan_for_hosts.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/cubit/paired_hosts_cubit.dart';
import 'package:air_remote/features/remote/data/datasources/fake_hid_transport.dart';
import 'package:air_remote/features/remote/data/datasources/platform_hid_transport.dart';
import 'package:air_remote/features/remote/data/datasources/sensors_motion_data_source.dart';
import 'package:air_remote/features/remote/data/repositories/motion_repository_impl.dart';
import 'package:air_remote/features/remote/data/repositories/remote_input_repository_impl.dart';
import 'package:air_remote/features/remote/domain/repositories/motion_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';
import 'package:air_remote/features/remote/domain/usecases/send_gamepad_input.dart';
import 'package:air_remote/features/remote/domain/usecases/send_keyboard_input.dart';
import 'package:air_remote/features/remote/domain/usecases/send_pointer_input.dart';
import 'package:air_remote/features/remote/domain/usecases/watch_gyroscope.dart';
import 'package:air_remote/features/remote/presentation/cubit/gamepad_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class App extends StatelessWidget {
  const new({
    required this.config,
    this.pairingRepository,
    this.remoteInputRepository,
    this.motionRepository,
    this.hidChannel,
    this.liquidGlass = LiquidGlassMode.always,
    super.key,
  });

  final AppConfig config;

  /// Overrides for the repositories, mainly for tests.
  final PairingRepository? pairingRepository;
  final RemoteInputRepository? remoteInputRepository;
  final MotionRepository? motionRepository;

  /// The Bluetooth HID channel used by the staging and production flavors.
  final HidChannel? hidChannel;

  /// Apple's Liquid Glass on every platform by default. Widget tests pass
  /// [LiquidGlassMode.auto], which draws frosted glass without shaders.
  final LiquidGlassMode liquidGlass;

  @override
  Widget build(BuildContext context) {
    final fake = config.useFakeBluetooth;
    final channel = hidChannel ?? HidChannel();
    final pairing =
        pairingRepository ??
        PairingRepositoryImpl(
          fake
              ? FakeBluetoothDataSource()
              : PlatformBluetoothDataSource(channel),
        );
    final input =
        remoteInputRepository ??
        RemoteInputRepositoryImpl(
          fake ? FakeHidTransport() : PlatformHidTransport(channel),
        );
    final motion =
        motionRepository ?? MotionRepositoryImpl(SensorsMotionDataSource());

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = HostScanCubit(scanForHosts: ScanForHosts(pairing));
            unawaited(cubit.startScan());
            return cubit;
          },
        ),
        BlocProvider(
          create: (_) =>
              PairedHostsCubit(getPairedHosts: GetPairedHosts(pairing)),
        ),
        BlocProvider(
          create: (_) => ConnectionBloc(
            requestPairing: RequestPairing(pairing),
            confirmPairing: ConfirmPairing(pairing),
            disconnectFromHost: DisconnectFromHost(pairing),
          ),
        ),
        BlocProvider(create: (_) => SettingsCubit()),
        BlocProvider(create: (_) => RemoteModeCubit()),
        BlocProvider(
          create: (_) => PointerCubit(
            sendPointerInput: SendPointerInput(input),
            watchGyroscope: WatchGyroscope(motion),
          ),
        ),
        BlocProvider(
          create: (_) =>
              GamepadCubit(sendGamepadInput: SendGamepadInput(input)),
        ),
        BlocProvider(
          create: (_) =>
              KeyboardCubit(sendKeyboardInput: SendKeyboardInput(input)),
        ),
      ],
      child: BlocListener<ConnectionBloc, ConnectionState>(
        listenWhen: (_, current) => current is ConnectionEstablished,
        listener: (context, _) {
          unawaited(context.read<PairedHostsCubit>().load());
        },
        child: UnaApp(
          title: config.appName,
          theme: UnaThemeData(liquidGlass: LiquidGlassTheme(mode: liquidGlass)),
          darkTheme: UnaThemeData(
            brightness: Brightness.dark,
            liquidGlass: LiquidGlassTheme(mode: liquidGlass),
          ),
          themeMode: UnaThemeMode.system,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeGate(),
        ),
      ),
    );
  }
}
