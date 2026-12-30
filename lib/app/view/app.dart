import 'dart:async';

import 'package:air_remote/app/view/home_gate.dart';
import 'package:air_remote/core/flavor.dart';
import 'package:air_remote/core/hid/hid_channel.dart';
import 'package:air_remote/features/pairing/data/datasources/fake_bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/datasources/platform_bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/repositories/pairing_repository_impl.dart';
import 'package:air_remote/features/pairing/data/repositories/preferences_known_devices_repository.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/known_devices_repository.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';
import 'package:air_remote/features/pairing/domain/usecases/confirm_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/disconnect_from_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/load_known_devices.dart';
import 'package:air_remote/features/pairing/domain/usecases/request_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/save_known_devices.dart';
import 'package:air_remote/features/pairing/domain/usecases/scan_for_hosts.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:air_remote/features/remote/data/datasources/fake_hid_transport.dart';
import 'package:air_remote/features/remote/data/datasources/platform_hid_transport.dart';
import 'package:air_remote/features/remote/data/datasources/sensors_motion_data_source.dart';
import 'package:air_remote/features/remote/data/repositories/motion_repository_impl.dart';
import 'package:air_remote/features/remote/data/repositories/remote_input_repository_impl.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/domain/repositories/motion_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';
import 'package:air_remote/features/remote/domain/usecases/send_gamepad_input.dart';
import 'package:air_remote/features/remote/domain/usecases/send_keyboard_input.dart';
import 'package:air_remote/features/remote/domain/usecases/send_media_input.dart';
import 'package:air_remote/features/remote/domain/usecases/send_pointer_input.dart';
import 'package:air_remote/features/remote/domain/usecases/watch_gyroscope.dart';
import 'package:air_remote/features/remote/presentation/cubit/gamepad_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/media_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/seek_cubit.dart';
import 'package:air_remote/features/settings/data/repositories/preferences_settings_repository.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/domain/repositories/settings_repository.dart';
import 'package:air_remote/features/settings/domain/usecases/load_settings.dart';
import 'package:air_remote/features/settings/domain/usecases/save_settings.dart';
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
    this.settingsRepository,
    this.knownDevicesRepository,
    super.key,
  });

  final AppConfig config;

  /// Overrides for the repositories, mainly for tests.
  final PairingRepository? pairingRepository;
  final RemoteInputRepository? remoteInputRepository;
  final MotionRepository? motionRepository;

  /// The Bluetooth HID channel used by the staging and production flavors.
  final HidChannel? hidChannel;

  /// Where the settings are kept; the platform's key-value store by default.
  final SettingsRepository? settingsRepository;

  /// Where the start page's devices are kept.
  final KnownDevicesRepository? knownDevicesRepository;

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
    final settings = settingsRepository ?? PreferencesSettingsRepository();
    final known = knownDevicesRepository ?? PreferencesKnownDevicesRepository();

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
            disconnectFromHost: DisconnectFromHost(pairing),
          ),
        ),
        BlocProvider(
          create: (_) {
            final cubit = SettingsCubit(
              loadSettings: LoadSettings(settings),
              saveSettings: SaveSettings(settings),
            );
            unawaited(cubit.load());
            return cubit;
          },
        ),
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
        BlocProvider(
          create: (_) => MediaCubit(sendMediaInput: SendMediaInput(input)),
        ),
        BlocProvider(
          create: (_) => SeekCubit(sendMediaInput: SendMediaInput(input)),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ConnectionBloc, ConnectionState>(
            listenWhen: (_, current) => current is ConnectionEstablished,
            listener: (context, state) {
              final host = (state as ConnectionEstablished).host;
              context.read<KnownDevicesCubit>().remember(host);
              final settings = context.read<SettingsCubit>();
              // A TV starts on the remote, a computer on the mouse, as far
              // as those tabs are shown.
              context.read<RemoteModeCubit>().select(
                settings.state.settings.visibleOr(
                  host.kind == HostKind.tv
                      ? RemoteMode.remote
                      : RemoteMode.pointer,
                ),
              );
            },
          ),
          // The mouse follows the mouse settings.
          BlocListener<SettingsCubit, SettingsState>(
            listenWhen: (previous, current) =>
                previous.settings.sensitivity != current.settings.sensitivity ||
                previous.settings.gyroEnabled != current.settings.gyroEnabled ||
                previous.loaded != current.loaded,
            listener: (context, state) {
              final pointer = context.read<PointerCubit>()
                ..setSensitivity(state.settings.sensitivity);
              unawaited(
                pointer.setGyroEnabled(enabled: state.settings.gyroEnabled),
              );
            },
          ),
          // A tab that is put away is left for the first one shown.
          BlocListener<SettingsCubit, SettingsState>(
            listenWhen: (previous, current) =>
                previous.settings.hiddenModes != current.settings.hiddenModes,
            listener: (context, state) {
              final modes = context.read<RemoteModeCubit>();
              modes.select(state.settings.visibleOr(modes.state));
            },
          ),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          buildWhen: (previous, current) =>
              previous.settings.appearance != current.settings.appearance ||
              previous.settings.haptics != current.settings.haptics,
          builder: (context, state) {
            final haptics = state.settings.haptics;
            return UnaApp(
              title: config.appName,
              theme: UnaThemeData(haptics: haptics),
              darkTheme: UnaThemeData(
                brightness: Brightness.dark,
                haptics: haptics,
              ),
              themeMode: switch (state.settings.appearance) {
                Appearance.system => UnaThemeMode.system,
                Appearance.light => UnaThemeMode.light,
                Appearance.dark => UnaThemeMode.dark,
              },
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const _StartupReconnect(child: HomeGate()),
            );
          },
        ),
      ),
    );
  }
}

/// Connects once to the device used last, when the app starts and both the
/// settings and the devices are in, if the user wants that.
class _StartupReconnect extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_StartupReconnect> createState() => _StartupReconnectState();
}

class _StartupReconnectState extends State<_StartupReconnect> {
  bool _done = false;

  void _reconnect() {
    final settings = context.read<SettingsCubit>().state;
    final known = context.read<KnownDevicesCubit>().state;
    if (_done || !settings.loaded || !known.loaded) return;
    _done = true;
    final last = known.last;
    final connection = context.read<ConnectionBloc>();
    if (settings.settings.autoReconnect &&
        last != null &&
        connection.state is ConnectionIdle) {
      connection.add(ConnectionRequested(last.host));
    }
  }

  @override
  void initState() {
    super.initState();
    // Both may be in already.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reconnect();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (previous, current) => previous.loaded != current.loaded,
          listener: (_, _) => _reconnect(),
        ),
        BlocListener<KnownDevicesCubit, KnownDevicesState>(
          listenWhen: (previous, current) => previous.loaded != current.loaded,
          listener: (_, _) => _reconnect(),
        ),
      ],
      child: widget.child,
    );
  }
}
