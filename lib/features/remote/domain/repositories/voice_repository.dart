/// What happened when the user started talking.
enum VoiceStart {
  /// The TV listens to the phone's microphone.
  listening,

  /// The user did not allow the microphone.
  denied,

  /// The TV has no voice search, or no TV is connected over Wi-Fi.
  unavailable,
}

/// Speaks to the TV's voice search through the phone's microphone.
abstract interface class VoiceRepository {
  Future<VoiceStart> start();

  /// Sends what was said; the TV answers on its screen.
  Future<void> stop();
}
