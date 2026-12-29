import 'package:air_remote/features/pairing/data/datasources/fake_bluetooth_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final dataSource = FakeBluetoothDataSource();

  test('scan finds two laptops', () async {
    final hosts = await dataSource.scan().first;
    expect(hosts.map((h) => h.name), ['Work laptop', 'Home laptop']);
  });

  test('pairing returns a six digit code', () async {
    expect(await dataSource.requestPairing('AA'), hasLength(6));
    await dataSource.confirmPairing();
    await dataSource.disconnect();
  });
}
