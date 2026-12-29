import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';

/// In-memory stand-in until the platform Bluetooth integration exists.
class FakeBluetoothDataSource implements BluetoothDataSource {
  static const _hosts = [
    HostDevice(address: 'AA:BB:CC:00:00:01', name: 'Work laptop'),
    HostDevice(address: 'AA:BB:CC:00:00:02', name: 'Home laptop'),
  ];

  @override
  Stream<List<HostDevice>> scan() async* {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    yield _hosts;
  }

  @override
  Future<void> connect(String address) =>
      Future<void>.delayed(const Duration(milliseconds: 400));

  @override
  Future<void> disconnect() => Future<void>.value();
}
