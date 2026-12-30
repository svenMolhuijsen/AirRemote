import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';

/// In-memory stand-in until the platform Bluetooth integration exists.
class FakeBluetoothDataSource implements BluetoothDataSource {
  static const _hosts = [
    HostDevice(address: 'AA:BB:CC:00:00:01', name: 'Work laptop', paired: true),
    HostDevice(address: 'AA:BB:CC:00:00:02', name: 'Home laptop'),
    HostDevice(
      address: 'AA:BB:CC:00:00:03',
      name: 'Living room TV',
      kind: HostKind.tv,
    ),
  ];

  @override
  Stream<List<HostDevice>> scan() async* {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    yield _hosts;
  }

  @override
  Future<String?> requestPairing(String address) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return '482913';
  }

  @override
  Future<void> confirmPairing() => Future<void>.value();

  @override
  Future<void> disconnect() => Future<void>.value();

  @override
  Future<void> openBluetoothSettings() => Future<void>.value();

  @override
  Future<String> makeVisible() async => 'AirRemote phone';

  @override
  Stream<HostDevice> incomingConnections() => const Stream.empty();

  @override
  Stream<String> droppedConnections() => const Stream.empty();
}
