/// The phone's microphone, as raw audio.
abstract interface class Microphone {
  /// Asks for the microphone permission when needed; false when refused.
  Future<bool> allow();

  /// Records 16-bit little-endian mono PCM at [sampleRate] until [stop].
  Future<Stream<List<int>>> start({required int sampleRate});

  Future<void> stop();
}
