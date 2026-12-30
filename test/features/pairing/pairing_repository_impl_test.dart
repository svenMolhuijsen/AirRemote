import 'dart:async';

import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/datasources/wifi_data_source.dart';
import 'package:air_remote/features/pairing/data/repositories/pairing_repository_impl.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockBluetooth extends Mock implements BluetoothDataSource;

class _MockWifi extends Mock implements WifiDataSource;

void main() {
  const tv = HostDevice(
    address: '192.168.1.20',
    name: 'Google TV',
    kind: HostKind.tv,
    link: HostLink.wifi,
  );

  late _MockBluetooth bluetooth;
  late _MockWifi wifi;
  late ActiveLink active;

  setUpAll(() => registerFallbackValue(tv));

  setUp(() {
    bluetooth = _MockBluetooth();
    wifi = _MockWifi();
    active = ActiveLink();
    when(() => bluetooth.requestPairing(any()))
        .thenAnswer((_) async => '111222');
    when(() => bluetooth.confirmPairing()).thenAnswer((_) async {});
    when(() => bluetooth.disconnect()).thenAnswer((_) async {});
    when(() => bluetooth.openBluetoothSettings()).thenAnswer((_) async {});
    when(() => wifi.requestPairing(any()))
        .thenAnswer((_) async => const EnterCode());
    when(() => wifi.confirmPairing(code: any(named: 'code')))
        .thenAnswer((_) async {});
    when(() => wifi.disconnect()).thenAnswer((_) async {});
  });

  group('Bluetooth only', () {
    late PairingRepositoryImpl repository;

    setUp(() => repository = PairingRepositoryImpl(bluetooth, active: active));

    test('scans with Bluetooth', () {
      when(() => bluetooth.scan()).thenAnswer((_) => Stream.value([testHost]));
      expect(repository.scanForHosts(), emits([testHost]));
    });

    test('a code to compare, or none', () async {
      expect(
        await repository.requestPairing(testHost),
        const CompareCode('111222'),
      );
      verify(() => bluetooth.requestPairing(testHost.address)).called(1);
      when(() => bluetooth.requestPairing(any())).thenAnswer((_) async => null);
      expect(await repository.requestPairing(testHost), const NoPrompt());
    });

    test('a Wi-Fi host without a Wi-Fi side goes to Bluetooth', () async {
      await repository.requestPairing(tv);
      verify(() => bluetooth.requestPairing(tv.address)).called(1);
      await repository.confirmPairing(code: '123456');
      verify(() => bluetooth.confirmPairing()).called(1);
    });

    test('confirm marks Bluetooth active; disconnect clears it', () async {
      await repository.requestPairing(testHost);
      await repository.confirmPairing();
      expect(active.value, HostLink.bluetooth);
      await repository.disconnect();
      verify(() => bluetooth.disconnect()).called(1);
      expect(active.value, isNull);
      await repository.openBluetoothSettings();
      verify(() => bluetooth.openBluetoothSettings()).called(1);
    });

    test('visibility, incoming and dropped hosts come from Bluetooth', () {
      when(() => bluetooth.makeVisible()).thenAnswer((_) async => 'Phone');
      when(() => bluetooth.incomingConnections())
          .thenAnswer((_) => Stream.value(testHost));
      when(() => bluetooth.droppedConnections())
          .thenAnswer((_) => Stream.value('AA'));
      expect(repository.makePhoneVisible(), completion('Phone'));
      expect(
        repository.incomingConnections().first.then((host) {
          expect(active.value, HostLink.bluetooth);
          return host;
        }),
        completion(testHost),
      );
      expect(repository.droppedConnections(), emits('AA'));
    });
  });

  group('with Wi-Fi', () {
    late PairingRepositoryImpl repository;

    setUp(
      () => repository = PairingRepositoryImpl(
        bluetooth,
        active: active,
        wifi: wifi,
      ),
    );

    test('scans both and lists them together', () async {
      final nearby = StreamController<List<HostDevice>>();
      final network = StreamController<List<HostDevice>>();
      when(() => bluetooth.scan()).thenAnswer((_) => nearby.stream);
      when(() => wifi.scan()).thenAnswer((_) => network.stream);
      final lists = <List<HostDevice>>[];
      final subscription = repository.scanForHosts().listen(lists.add);
      nearby.add([testHost]);
      await Future<void>.delayed(Duration.zero);
      network.add([tv]);
      await Future<void>.delayed(Duration.zero);
      // A broken network scan keeps the Bluetooth hosts.
      network.addError(Exception('no multicast'));
      await Future<void>.delayed(Duration.zero);
      expect(lists, [
        [testHost],
        [testHost, tv],
      ]);
      await subscription.cancel();
    });

    test('a Bluetooth scan error still reaches the page', () {
      when(() => bluetooth.scan())
          .thenAnswer((_) => Stream.error(Exception('off')));
      when(() => wifi.scan()).thenAnswer((_) => const Stream.empty());
      expect(repository.scanForHosts(), emitsError(isA<Exception>()));
    });

    test('pairs a Wi-Fi host over Wi-Fi with the typed code', () async {
      expect(await repository.requestPairing(tv), const EnterCode());
      await repository.confirmPairing(code: 'A1B2C3');
      verify(() => wifi.confirmPairing(code: 'A1B2C3')).called(1);
      expect(active.value, HostLink.wifi);
      await repository.disconnect();
      verify(() => wifi.disconnect()).called(1);
      verifyNever(() => bluetooth.disconnect());
      expect(active.value, isNull);
    });

    test('a Wi-Fi host is described by Wi-Fi, others stay as they are', () {
      const described = HostDevice(
        address: '192.168.1.20',
        name: 'TV',
        platform: 'Google TV',
      );
      when(() => wifi.describe(tv)).thenReturn(described);
      expect(repository.describe(tv), described);
      expect(repository.describe(testHost), testHost);
      expect(PairingRepositoryImpl(bluetooth, active: active).describe(tv), tv);
    });

    test('dropped hosts come from both', () async {
      when(() => bluetooth.droppedConnections())
          .thenAnswer((_) => Stream.value('AA'));
      when(() => wifi.droppedConnections())
          .thenAnswer((_) => Stream.value('192.168.1.20'));
      final dropped = <String>[];
      final subscription = repository.droppedConnections().listen(dropped.add);
      await Future<void>.delayed(Duration.zero);
      expect(dropped, unorderedEquals(['AA', '192.168.1.20']));
      await subscription.cancel();
    });
  });
}
