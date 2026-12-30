import 'package:air_remote/features/remote/domain/repositories/voice_repository.dart';

class TalkToTv {
  const new(this._repository);

  final VoiceRepository _repository;

  Future<VoiceStart> start() => _repository.start();

  Future<void> stop() => _repository.stop();
}
