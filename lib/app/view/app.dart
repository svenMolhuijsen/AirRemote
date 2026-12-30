import 'package:air_remote/app/view/app_view.dart';
import 'package:air_remote/app/view/app_wiring.dart';
import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/core/flavor.dart';
import 'package:air_remote/core/googletv/direct_google_tv_client.dart';
import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/core/googletv/google_tv_store.dart';
import 'package:air_remote/core/hid/hid_channel.dart';
import 'package:air_remote/features/pairing/data/datasources/fake_bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/datasources/google_tv_data_source.dart';
import 'package:air_remote/features/pairing/data/datasources/platform_bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/repositories/pairing_repository_impl.dart';
import 'package:air_remote/features/pairing/data/repositories/preferences_known_devices_repository.dart';
import 'package:air_remote/features/pairing/domain/repositories/known_devices_repository.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';
import 'package:air_remote/features/pairing/presentation/pairing_providers.dart';
import 'package:air_remote/features/remote/data/datasources/fake_hid_transport.dart';
import 'package:air_remote/features/remote/data/datasources/google_tv_transport.dart';
import 'package:air_remote/features/remote/data/datasources/platform_hid_transport.dart';
import 'package:air_remote/features/remote/data/datasources/record_microphone.dart';
import 'package:air_remote/features/remote/data/datasources/routing_hid_transport.dart';
import 'package:air_remote/features/remote/data/datasources/sensors_motion_data_source.dart';
import 'package:air_remote/features/remote/data/repositories/motion_repository_impl.dart';
import 'package:air_remote/features/remote/data/repositories/remote_input_repository_impl.dart';
import 'package:air_remote/features/remote/data/repositories/tv_apps_repository_impl.dart';
import 'package:air_remote/features/remote/data/repositories/tv_typing_repository_impl.dart';
import 'package:air_remote/features/remote/data/repositories/voice_repository_impl.dart';
import 'package:air_remote/features/remote/domain/repositories/motion_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/tv_apps_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/tv_typing_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/voice_repository.dart';
import 'package:air_remote/features/remote/presentation/remote_providers.dart';
import 'package:air_remote/features/settings/data/repositories/preferences_settings_repository.dart';
import 'package:air_remote/features/settings/domain/repositories/settings_repository.dart';
import 'package:air_remote/features/settings/presentation/settings_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The composition root: picks the repositories for the flavor and stacks
/// each feature's providers, the wiring between them and the app.
///
/// Each feature builds its own cubits ([PairingProviders],
/// [SettingsProviders], [RemoteProviders]); [AppWiring] connects them.
class App extends StatelessWidget {
  const new({
    required this.config,
    this.pairingRepository,
    this.remoteInputRepository,
    this.motionRepository,
    this.hidChannel,
    this.settingsRepository,
    this.knownDevicesRepository,
    this.googleTv,
    this.tvAppsRepository,
    this.voiceRepository,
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

  /// The Wi-Fi link to Google TVs; off in the development flavor.
  final GoogleTvLink? googleTv;

  /// Where the apps seen on the TV are kept.
  final TvAppsRepository? tvAppsRepository;

  /// The phone's microphone to the TV's voice search.
  final VoiceRepository? voiceRepository;

  @override
  Widget build(BuildContext context) {
    final fake = config.useFakeBluetooth;
    final channel = hidChannel ?? HidChannel();
    final tv =
        googleTv ??
        (fake
            ? null
            : GoogleTvLink(
                client: const DirectGoogleTvClient(),
                store: SecureGoogleTvStore(),
              ));

    return MultiRepositoryProvider(
      providers: [
        // Which link the connection uses; pairing sets it, input reads it.
        RepositoryProvider(create: (_) => ActiveLink()),
        RepositoryProvider<PairingRepository>(
          create: (context) =>
              pairingRepository ??
              PairingRepositoryImpl(
                fake
                    ? FakeBluetoothDataSource()
                    : PlatformBluetoothDataSource(channel),
                active: context.read<ActiveLink>(),
                wifi: tv == null ? null : GoogleTvDataSource(tv),
              ),
        ),
        RepositoryProvider<KnownDevicesRepository>(
          create: (_) =>
              knownDevicesRepository ?? PreferencesKnownDevicesRepository(),
        ),
        RepositoryProvider<RemoteInputRepository>(
          create: (context) =>
              remoteInputRepository ??
              RemoteInputRepositoryImpl(
                RoutingHidTransport(
                  fake ? FakeHidTransport() : PlatformHidTransport(channel),
                  active: context.read<ActiveLink>(),
                  wifi: tv == null ? null : GoogleTvTransport(tv),
                ),
              ),
        ),
        RepositoryProvider<TvAppsRepository>(
          create: (_) => tvAppsRepository ?? TvAppsRepositoryImpl(link: tv),
        ),
        RepositoryProvider<TvTypingRepository>(
          create: (_) => TvTypingRepositoryImpl(link: tv),
        ),
        RepositoryProvider<VoiceRepository>(
          create: (_) =>
              voiceRepository ??
              VoiceRepositoryImpl(microphone: RecordMicrophone(), link: tv),
        ),
        RepositoryProvider<MotionRepository>(
          create: (_) =>
              motionRepository ??
              MotionRepositoryImpl(SensorsMotionDataSource()),
        ),
        RepositoryProvider<SettingsRepository>(
          create: (_) => settingsRepository ?? PreferencesSettingsRepository(),
        ),
      ],
      child: SettingsProviders(
        child: PairingProviders(
          child: RemoteProviders(
            child: AppWiring(child: AppView(title: config.appName)),
          ),
        ),
      ),
    );
  }
}
