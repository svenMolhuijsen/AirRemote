import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:air_remote/features/pairing/domain/usecases/pick_reconnect_target.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pick = PickReconnectTarget();
  const last = HostDevice(address: 'L', name: 'Last');
  final devices = [
    KnownDevice(host: last, lastUsed: DateTime(2026, 12, 30)),
    KnownDevice(
      host: const HostDevice(address: 'O', name: 'Older'),
      lastUsed: DateTime(2026, 12),
    ),
  ];

  test('the device used last, when reconnecting is on', () {
    expect(pick(autoReconnect: true, devices: devices), last);
  });

  test('nothing when reconnecting is off or there are no devices', () {
    expect(pick(autoReconnect: false, devices: devices), isNull);
    expect(pick(autoReconnect: true, devices: const []), isNull);
  });
}
