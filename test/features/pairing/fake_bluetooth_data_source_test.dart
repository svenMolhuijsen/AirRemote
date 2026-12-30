import 'package:air_remote/features/pairing/data/datasources/fake_bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final dataSource = FakeBluetoothDataSource();

  test('scan finds two laptops', () async {
    final hosts = await dataSource.scan().first;
    expect(hosts.map((h) => h.name), [
      'Work laptop',
      'Home laptop',
      'Living room TV',
    ]);
    expect(hosts.last.kind, HostKind.tv);
    expect(hosts.first.paired, isTrue);
  });

  test('pairing returns a six digit code', () async {
    expect(await dataSource.requestPairing('AA'), hasLength(6));
    await dataSource.confirmPairing();
    await dataSource.disconnect();
    await dataSource.openBluetoothSettings();
  });

  test('is visible at once and nothing connects by itself', () async {
    expect(await dataSource.makeVisible(), isNotEmpty);
    expect(await dataSource.incomingConnections().isEmpty, isTrue);
    expect(await dataSource.droppedConnections().isEmpty, isTrue);
  });
}
