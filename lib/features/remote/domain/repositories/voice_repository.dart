import 'package:air_remote/features/remote/domain/entities/voice_start.dart';

/// Speaks to the TV's voice search through the phone's microphone.
abstract interface class VoiceRepository {
  Future<VoiceStart> start();

  /// Sends what was said; the TV answers on its screen.
  Future<void> stop();
}
