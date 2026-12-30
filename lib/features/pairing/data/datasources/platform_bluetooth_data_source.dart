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
      (items) => [for (final item in items) _host(item)],
    );
  }

  static HostDevice _host(Map<String, Object> item) => HostDevice(
    address: item['address']! as String,
    name: item['name']! as String,
    kind: HostKind.fromName(item['kind']),
    paired: item['paired'] == true,
  );

  /// Registers as a keyboard and mouse first, as [scan] does: a tile on the
  /// start page connects without the find page ever having been opened.
  @override
  Future<String?> requestPairing(String address) async {
    await _channel.prepare();
    return await _channel.requestPairing(address);
  }

  @override
  Future<void> confirmPairing() => _channel.confirmPairing();

  @override
  Future<void> disconnect() => _channel.disconnect();

  @override
  Future<void> openBluetoothSettings() => _channel.openBluetoothSettings();

  /// Registers first, so the laptop that finds the phone sees a keyboard
  /// and mouse.
  @override
  Future<String> makeVisible() async {
    await _channel.prepare();
    return await _channel.makeVisible();
  }

  @override
  Stream<HostDevice> incomingConnections() => _channel.incoming().map(_host);

  @override
  Stream<String> droppedConnections() => _channel.dropped();
}
