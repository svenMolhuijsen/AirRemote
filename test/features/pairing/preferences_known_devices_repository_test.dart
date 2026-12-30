import 'dart:convert';

import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/pairing/data/repositories/preferences_known_devices_repository.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing saved yet is an empty list', () async {
    expect(await PreferencesKnownDevicesRepository().load(), isEmpty);
  });

  test('what is saved comes back', () async {
    final devices = [
      KnownDevice(
        host: const HostDevice(
          address: 'T',
          name: 'BRAVIA',
          kind: HostKind.tv,
          paired: true,
        ),
        lastUsed: DateTime(2026, 12, 30, 10),
        label: 'Woonkamer',
      ),
      KnownDevice(
        host: const HostDevice(address: 'L', name: 'Laptop', paired: true),
        lastUsed: DateTime(2026, 12, 29),
      ),
      KnownDevice(
        host: const HostDevice(
          address: 'P',
          name: 'Pixel',
          kind: HostKind.phone,
          paired: true,
          link: HostLink.wifi,
          platform: 'Google TV',
          model: 'Google Chromecast',
        ),
        lastUsed: DateTime(2026, 12, 28),
      ),
    ];
    await PreferencesKnownDevicesRepository().save(devices);
    expect(await PreferencesKnownDevicesRepository().load(), devices);
  });

  test('bad entries are skipped, the good ones kept', () async {
    SharedPreferences.setMockInitialValues({
      'devices.known': jsonEncode([
        {
          'address': 'A',
          'name': 'Good',
          'kind': 'computer',
          'lastUsed': '2026-12-30T10:00:00.000',
          'label': '',
        },
        {'address': 'B'},
        'not a device',
        {'address': 'C', 'name': 'No date', 'lastUsed': 'never'},
      ]),
    });
    final loaded = await PreferencesKnownDevicesRepository().load();
    expect(loaded.map((d) => d.name), ['Good']);
    // An empty label is no label.
    expect(loaded.single.label, isNull);
  });

  test('a store that is not JSON is an empty list', () async {
    SharedPreferences.setMockInitialValues({'devices.known': '{nope'});
    expect(await PreferencesKnownDevicesRepository().load(), isEmpty);
  });
}
