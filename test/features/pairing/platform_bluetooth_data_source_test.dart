import 'package:air_remote/features/pairing/data/datasources/platform_bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  late MockHidChannel channel;
  late PlatformBluetoothDataSource dataSource;

  setUp(() {
    channel = MockHidChannel();
    dataSource = PlatformBluetoothDataSource(channel);
    when(channel.prepare).thenAnswer((_) async {});
    when(channel.confirmPairing).thenAnswer((_) async {});
    when(channel.disconnect).thenAnswer((_) async {});
    when(channel.openBluetoothSettings).thenAnswer((_) async {});
    when(() => channel.requestPairing(any())).thenAnswer((_) async => null);
  });

  test('prepares Bluetooth before scanning and maps devices', () async {
    when(channel.scan).thenAnswer(
      (_) => Stream.value([
        {'address': 'AA', 'name': 'Laptop', 'kind': 'computer', 'paired': true},
        {'address': 'BB', 'name': 'TV', 'kind': 'tv'},
        {'address': 'CC', 'name': 'Pixel', 'kind': 'phone'},
        {'address': 'DD', 'name': 'Odd', 'kind': 'toaster'},
      ]),
    );
    expect(await dataSource.scan().first, [
      const HostDevice(address: 'AA', name: 'Laptop', paired: true),
      const HostDevice(address: 'BB', name: 'TV', kind: HostKind.tv),
      const HostDevice(address: 'CC', name: 'Pixel', kind: HostKind.phone),
      // An unknown kind falls back to a computer.
      const HostDevice(address: 'DD', name: 'Odd'),
    ]);
    verifyInOrder([channel.prepare, channel.scan]);
  });

  test('a failed prepare fails the scan', () {
    when(channel.prepare).thenThrow(Exception('permission denied'));
    expect(dataSource.scan(), emitsError(isA<Exception>()));
  });

  test('forwards pairing calls', () async {
    expect(await dataSource.requestPairing('AA'), isNull);
    await dataSource.confirmPairing();
    await dataSource.disconnect();
    await dataSource.openBluetoothSettings();
    verify(channel.openBluetoothSettings).called(1);
    verify(() => channel.requestPairing('AA')).called(1);
    verify(channel.confirmPairing).called(1);
    verify(channel.disconnect).called(1);
  });

  test('registers before pairing, also without a scan first', () async {
    await dataSource.requestPairing('AA');
    verifyInOrder([channel.prepare, () => channel.requestPairing('AA')]);
  });

  test('a failed prepare fails the pairing', () {
    when(channel.prepare).thenThrow(Exception('Bluetooth is off'));
    expect(dataSource.requestPairing('AA'), throwsA(isA<Exception>()));
    verifyNever(() => channel.requestPairing(any()));
  });

  test('registers, then makes the phone visible', () async {
    when(channel.makeVisible).thenAnswer((_) async => 'A55');
    expect(await dataSource.makeVisible(), 'A55');
    verifyInOrder([channel.prepare, channel.makeVisible]);
  });

  test('maps hosts that connect by themselves', () {
    when(channel.incoming).thenAnswer(
      (_) => Stream.value({'address': 'EE', 'name': 'Mac', 'kind': 'computer'}),
    );
    expect(
      dataSource.incomingConnections(),
      emits(const HostDevice(address: 'EE', name: 'Mac')),
    );
  });

  test('passes on hosts that hung up', () {
    when(channel.dropped).thenAnswer((_) => Stream.value('EE'));
    expect(dataSource.droppedConnections(), emits('EE'));
  });
}
