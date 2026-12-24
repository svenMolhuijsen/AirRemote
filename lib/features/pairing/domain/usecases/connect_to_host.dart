import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class ConnectToHost {
  const new(this._repository);

  final PairingRepository _repository;

  Future<void> call(HostDevice host) => _repository.connect(host);
}
