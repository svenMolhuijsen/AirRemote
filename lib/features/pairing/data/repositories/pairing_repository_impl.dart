import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class PairingRepositoryImpl implements PairingRepository {
  new(this._dataSource);

  final BluetoothDataSource _dataSource;

  @override
  Stream<List<HostDevice>> scanForHosts() => _dataSource.scan();

  @override
  Future<String?> requestPairing(HostDevice host) =>
      _dataSource.requestPairing(host.address);

  @override
  Future<void> confirmPairing() => _dataSource.confirmPairing();

  @override
  Future<void> disconnect() => _dataSource.disconnect();

  @override
  Future<void> openBluetoothSettings() => _dataSource.openBluetoothSettings();

  @override
  Future<String> makePhoneVisible() => _dataSource.makeVisible();

  @override
  Stream<HostDevice> incomingConnections() => _dataSource.incomingConnections();

  @override
  Stream<String> droppedConnections() => _dataSource.droppedConnections();
}
