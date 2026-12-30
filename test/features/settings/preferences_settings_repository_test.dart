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
      theme: AppTheme.neon,
      haptics: false,
      autoReconnect: false,
      sensitivity: 2.5,
      gyroEnabled: false,
      hiddenModes: {RemoteMode.gamepad, RemoteMode.keyboard},
    );
    await PreferencesSettingsRepository().save(settings);

    expect(await PreferencesSettingsRepository().load(), settings);
  });

  test('broken or unknown values fall back', () async {
    SharedPreferences.setMockInitialValues({
      'settings.appearance': 'sepia',
      'settings.theme': 'vaporwave',
      'settings.hiddenModes': ['gamepad', 'remote', 'pointer', 'keyboard'],
    });
    final loaded = await PreferencesSettingsRepository().load();
    expect(loaded.appearance, Appearance.system);
    expect(loaded.theme, AppTheme.slate);
    // Never every tab hidden.
    expect(loaded.hiddenModes, isEmpty);
  });
}
