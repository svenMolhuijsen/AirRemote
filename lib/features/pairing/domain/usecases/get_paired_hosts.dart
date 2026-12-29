import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class GetPairedHosts {
  const new(this._repository);

  final PairingRepository _repository;

  Future<List<HostDevice>> call() => _repository.pairedHosts();
}
