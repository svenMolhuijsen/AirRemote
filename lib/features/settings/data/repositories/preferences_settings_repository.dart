import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/domain/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the settings in the platform's key-value store.
class PreferencesSettingsRepository implements SettingsRepository {
  new({Future<SharedPreferences>? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance();

  final Future<SharedPreferences> _preferences;

  static const _appearance = 'settings.appearance';
  static const _haptics = 'settings.haptics';
  static const _autoReconnect = 'settings.autoReconnect';
  static const _sensitivity = 'settings.sensitivity';
  static const _gyroEnabled = 'settings.gyroEnabled';
  static const _hostAddress = 'settings.lastHost.address';
  static const _hostName = 'settings.lastHost.name';
  static const _hostKind = 'settings.lastHost.kind';
  static const _hiddenModes = 'settings.hiddenModes';

  @override
  Future<AppSettings> load() async {
    final prefs = await _preferences;
    const defaults = AppSettings();

    T? pick<T extends Enum>(List<T> values, String? name) {
      for (final value in values) {
        if (value.name == name) return value;
      }
      return null;
    }

    final hidden = {
      for (final name in prefs.getStringList(_hiddenModes) ?? const <String>[])
        ?pick(RemoteMode.values, name),
    };
    final address = prefs.getString(_hostAddress);
    final name = prefs.getString(_hostName);
    return AppSettings(
      // Never every tab: a broken save falls back to showing them all.
      hiddenModes: hidden.length < RemoteMode.values.length ? hidden : const {},
      appearance:
          pick(Appearance.values, prefs.getString(_appearance)) ??
          defaults.appearance,
      haptics: prefs.getBool(_haptics) ?? defaults.haptics,
      autoReconnect: prefs.getBool(_autoReconnect) ?? defaults.autoReconnect,
      sensitivity: prefs.getDouble(_sensitivity) ?? defaults.sensitivity,
      gyroEnabled: prefs.getBool(_gyroEnabled) ?? defaults.gyroEnabled,
      lastHost: address == null || name == null
          ? null
          : HostDevice(
              address: address,
              name: name,
              kind:
                  pick(HostKind.values, prefs.getString(_hostKind)) ??
                  HostKind.computer,
            ),
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    final prefs = await _preferences;
    await prefs.setString(_appearance, settings.appearance.name);
    await prefs.setBool(_haptics, settings.haptics);
    await prefs.setBool(_autoReconnect, settings.autoReconnect);
    await prefs.setDouble(_sensitivity, settings.sensitivity);
    await prefs.setBool(_gyroEnabled, settings.gyroEnabled);
    await prefs.setStringList(_hiddenModes, [
      for (final mode in settings.hiddenModes) mode.name,
    ]);
    final host = settings.lastHost;
    if (host != null) {
      await prefs.setString(_hostAddress, host.address);
      await prefs.setString(_hostName, host.name);
      await prefs.setString(_hostKind, host.kind.name);
    }
  }
}
