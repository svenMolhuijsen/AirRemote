import 'package:air_remote/core/hid/hid_channel.dart';
import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';

class PlatformBluetoothDataSource implements BluetoothDataSource {
  const new(this._channel);

  final HidChannel _channel;

  @override
  Stream<List<HostDevice>> scan() async* {
    await _channel.prepare();
    yield* _channel.scan().map(
      (items) => [
        for (final item in items)
          HostDevice(
            address: item['address']! as String,
            name: item['name']! as String,
            kind: HostKind.fromName(item['kind']),
            paired: item['paired'] == true,
          ),
      ],
    );
  }

  @override
  Future<String?> requestPairing(String address) =>
      _channel.requestPairing(address);

  @override
  Future<void> confirmPairing() => _channel.confirmPairing();

  @override
  Future<void> disconnect() => _channel.disconnect();

  @override
  Future<void> openBluetoothSettings() => _channel.openBluetoothSettings();
}
