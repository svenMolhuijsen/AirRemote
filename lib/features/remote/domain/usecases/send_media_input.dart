import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';

class SendMediaInput {
  const new(this._repository);

  final RemoteInputRepository _repository;

  Future<void> call(MediaKey key) => _repository.pressMedia(key);
}
