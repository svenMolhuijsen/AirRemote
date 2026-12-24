import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class PairingRepositoryImpl implements PairingRepository {
  const new(this._dataSource);

  final BluetoothDataSource _dataSource;

  @override
  Stream<List<HostDevice>> scanForHosts() => _dataSource.scan();

  @override
  Future<void> connect(HostDevice host) => _dataSource.connect(host.address);

  @override
  Future<void> disconnect() => _dataSource.disconnect();
}
