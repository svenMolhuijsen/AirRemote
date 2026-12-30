import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

class MakePhoneVisible {
  const new(this._repository);

  final PairingRepository _repository;

  Future<String> call() => _repository.makePhoneVisible();
}
