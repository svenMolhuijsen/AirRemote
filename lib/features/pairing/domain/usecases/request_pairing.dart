import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class RequestPairing {
  const new(this._repository);

  final PairingRepository _repository;

  Future<String?> call(HostDevice host) => _repository.requestPairing(host);
}
