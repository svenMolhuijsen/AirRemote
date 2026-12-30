import 'package:air_remote/features/remote/domain/entities/voice_start.dart';
import 'package:air_remote/features/remote/domain/repositories/voice_repository.dart';

/// Talks to the TV's voice search: [start] opens it, [stop] sends what was
/// said.
class TalkToTv {
  const new(this._repository);

  final VoiceRepository _repository;

  Future<VoiceStart> start() => _repository.start();

  Future<void> stop() => _repository.stop();
}
