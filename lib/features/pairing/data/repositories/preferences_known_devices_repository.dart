import 'dart:convert';

import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/known_devices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the known devices as JSON in the platform's key-value store.
class PreferencesKnownDevicesRepository implements KnownDevicesRepository {
  new({Future<SharedPreferences>? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance();

  final Future<SharedPreferences> _preferences;

  static const _key = 'devices.known';

  @override
  Future<List<KnownDevice>> load() async {
    final raw = (await _preferences).getString(_key);
    if (raw == null) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List<Object?>) ?_fromJson(item),
      ];
    } on FormatException {
      return const [];
    }
  }

  @override
  Future<void> save(List<KnownDevice> devices) async {
    await (await _preferences).setString(
      _key,
      jsonEncode([for (final device in devices) _toJson(device)]),
    );
  }

  static Map<String, Object?> _toJson(KnownDevice device) => {
    'address': device.host.address,
    'name': device.host.name,
    'kind': device.host.kind.name,
    'link': device.host.link.name,
    'platform': device.host.platform,
    'model': device.host.model,
    'lastUsed': device.lastUsed.toIso8601String(),
    'label': device.label,
  };

  /// Null for an entry that is not a device, so one bad entry does not
  /// lose the others.
  static KnownDevice? _fromJson(Object? item) {
    if (item is! Map<String, Object?>) return null;
    final address = item['address'];
    final name = item['name'];
    final lastUsed = DateTime.tryParse('${item['lastUsed']}');
    if (address is! String || name is! String || lastUsed == null) {
      return null;
    }
    final label = item['label'];
    final platform = item['platform'];
    final model = item['model'];
    return KnownDevice(
      host: HostDevice(
        address: address,
        name: name,
        kind: HostKind.fromName(item['kind']),
        link: HostLink.fromName(item['link']),
        paired: true,
        platform: platform is String ? platform : null,
        model: model is String ? model : null,
      ),
      lastUsed: lastUsed,
      label: label is String && label.isNotEmpty ? label : null,
    );
  }
}
