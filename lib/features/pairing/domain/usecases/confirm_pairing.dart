import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class ConfirmPairing {
  const new(this._repository);

  final PairingRepository _repository;

  Future<void> call() => _repository.confirmPairing();
}
