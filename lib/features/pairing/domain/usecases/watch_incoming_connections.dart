import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class WatchIncomingConnections {
  const new(this._repository);

  final PairingRepository _repository;

  Stream<HostDevice> call() => _repository.incomingConnections();
}
