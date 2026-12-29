import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class ScanForHosts {
  const new(this._repository);

  final PairingRepository _repository;

  Stream<List<HostDevice>> call() => _repository.scanForHosts();
}
