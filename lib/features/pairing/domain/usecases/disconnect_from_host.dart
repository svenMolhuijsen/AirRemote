import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class DisconnectFromHost {
  const new(this._repository);

  final PairingRepository _repository;

  Future<void> call() => _repository.disconnect();
}
