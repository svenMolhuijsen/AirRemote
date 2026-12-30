import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/domain/repositories/settings_repository.dart';
import 'package:air_remote/features/settings/domain/usecases/load_settings.dart';
import 'package:air_remote/features/settings/domain/usecases/save_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements SettingsRepository;

void main() {
  late _MockRepository repository;

  setUpAll(() => registerFallbackValue(const AppSettings()));

  setUp(() {
    repository = _MockRepository();
    when(() => repository.save(any())).thenAnswer((_) async {});
  });

  SettingsCubit build() => SettingsCubit(
    loadSettings: LoadSettings(repository),
    saveSettings: SaveSettings(repository),
  );

  const tv = HostDevice(address: 'TV', name: 'TV', kind: HostKind.tv);

  blocTest<SettingsCubit, SettingsState>(
    'loads the saved settings',
    setUp: () =>
        when(() => repository.load())
            .thenAnswer((_) async => const AppSettings(haptics: false)),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => const [
      SettingsState(settings: AppSettings(haptics: false), loaded: true),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'every change is kept and saved',
    build: build,
    act: (cubit) => cubit
      ..setAppearance(Appearance.dark)
      ..setHaptics(value: false)
      ..setAutoReconnect(value: false)
      ..setSensitivity(2)
      ..setGyroEnabled(value: false)
      ..rememberHost(tv)
      ..rememberHost(tv),
    expect: () => const [
      SettingsState(settings: AppSettings(appearance: Appearance.dark)),
      SettingsState(
        settings: AppSettings(appearance: Appearance.dark, haptics: false),
      ),
      SettingsState(
        settings: AppSettings(
          appearance: Appearance.dark,
          haptics: false,
          autoReconnect: false,
        ),
      ),
      SettingsState(
        settings: AppSettings(
          appearance: Appearance.dark,
          haptics: false,
          autoReconnect: false,
          sensitivity: 2,
        ),
      ),
      SettingsState(
        settings: AppSettings(
          appearance: Appearance.dark,
          haptics: false,
          autoReconnect: false,
          sensitivity: 2,
          gyroEnabled: false,
        ),
      ),
      SettingsState(
        settings: AppSettings(
          appearance: Appearance.dark,
          haptics: false,
          autoReconnect: false,
          sensitivity: 2,
          gyroEnabled: false,
          lastHost: tv,
        ),
      ),
    ],
    // The same host twice is saved once.
    verify: (_) => verify(() => repository.save(any())).called(6),
  );

  group('tabs', () {
    blocTest<SettingsCubit, SettingsState>(
      'can be hidden and shown again',
      build: build,
      act: (cubit) => cubit
        ..setModeVisible(RemoteMode.gamepad, visible: false)
        ..setModeVisible(RemoteMode.gamepad, visible: true),
      expect: () => const [
        SettingsState(settings: AppSettings(hiddenModes: {RemoteMode.gamepad})),
        SettingsState(),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'the last one shown stays',
      build: build,
      seed: () => const SettingsState(
        settings: AppSettings(
          hiddenModes: {
            RemoteMode.gamepad,
            RemoteMode.remote,
            RemoteMode.keyboard,
          },
        ),
      ),
      act: (cubit) => cubit.setModeVisible(RemoteMode.pointer, visible: false),
      expect: () => <SettingsState>[],
    );
  });

  test('visible tabs and the fallback for a hidden one', () {
    const settings = AppSettings(hiddenModes: {RemoteMode.gamepad});
    expect(settings.visibleModes, [
      RemoteMode.remote,
      RemoteMode.pointer,
      RemoteMode.keyboard,
    ]);
    expect(settings.visibleOr(RemoteMode.gamepad), RemoteMode.remote);
    expect(settings.visibleOr(RemoteMode.keyboard), RemoteMode.keyboard);
    expect(const AppSettings().copyWith(), const AppSettings());
  });
}
