import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class PairingRepositoryImpl implements PairingRepository {
  new(this._dataSource);

  final BluetoothDataSource _dataSource;
  final List<HostDevice> _paired = [];
  HostDevice? _pending;

  @override
  Stream<List<HostDevice>> scanForHosts() => _dataSource.scan();

  @override
  Future<String?> requestPairing(HostDevice host) async {
    final code = await _dataSource.requestPairing(host.address);
    _pending = host;
    return code;
  }

  @override
  Future<void> confirmPairing() async {
    await _dataSource.confirmPairing();
    final host = _pending;
    if (host != null && !_paired.contains(host)) {
      _paired.add(host);
    }
    _pending = null;
  }

  @override
  Future<void> disconnect() async {
    _pending = null;
    await _dataSource.disconnect();
  }

  @override
  Future<List<HostDevice>> pairedHosts() async => List.unmodifiable(_paired);
}
