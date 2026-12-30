import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/settings/data/repositories/preferences_settings_repository.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing saved yet gives the defaults', () async {
    expect(await PreferencesSettingsRepository().load(), const AppSettings());
  });

  test('what is saved comes back', () async {
    const settings = AppSettings(
      appearance: Appearance.dark,
      haptics: false,
      autoReconnect: false,
      sensitivity: 2.5,
      gyroEnabled: false,
      lastHost: HostDevice(
        address: 'TV',
        name: 'Living room',
        kind: HostKind.tv,
        paired: true,
      ),
      hiddenModes: {RemoteMode.gamepad, RemoteMode.keyboard},
    );
    await PreferencesSettingsRepository().save(settings);

    final loaded = await PreferencesSettingsRepository().load();
    // Whether a host is paired is not saved: the scan tells.
    expect(
      loaded,
      settings.copyWith(
        lastHost: const HostDevice(
          address: 'TV',
          name: 'Living room',
          kind: HostKind.tv,
        ),
      ),
    );
  });

  test('broken or unknown values fall back', () async {
    SharedPreferences.setMockInitialValues({
      'settings.appearance': 'sepia',
      'settings.lastHost.address': 'AA',
      'settings.lastHost.name': 'Laptop',
      'settings.lastHost.kind': 'fridge',
      'settings.hiddenModes': ['gamepad', 'remote', 'pointer', 'keyboard'],
    });
    final loaded = await PreferencesSettingsRepository().load();
    expect(loaded.appearance, Appearance.system);
    expect(loaded.lastHost?.kind, HostKind.computer);
    // Never every tab hidden.
    expect(loaded.hiddenModes, isEmpty);
  });

  test('half a saved host is no host', () async {
    SharedPreferences.setMockInitialValues({'settings.lastHost.address': 'AA'});
    expect((await PreferencesSettingsRepository().load()).lastHost, isNull);
  });
}
