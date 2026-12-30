/// What happened when the user started talking.
enum VoiceStart {
  /// The TV listens to the phone's microphone.
  listening,

  /// The user did not allow the microphone.
  denied,

  /// The TV has no voice search, or no TV is connected over Wi-Fi.
  unavailable,
}
