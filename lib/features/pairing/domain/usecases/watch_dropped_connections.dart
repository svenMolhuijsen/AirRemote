import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class WatchDroppedConnections {
  const new(this._repository);

  final PairingRepository _repository;

  Stream<String> call() => _repository.droppedConnections();
}
