// Glue to the platform recorder; VoiceRepositoryImpl holds the logic and is
// tested with a fake microphone.
// coverage:ignore-file
import 'package:air_remote/features/remote/data/datasources/microphone.dart';
import 'package:record/record.dart';

/// [Microphone] on top of the `record` package.
class RecordMicrophone implements Microphone {
  final _recorder = AudioRecorder();

  @override
  Future<bool> allow() => _recorder.hasPermission();

  @override
  Future<Stream<List<int>>> start({required int sampleRate}) =>
      _recorder.startStream(
        RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: sampleRate,
          numChannels: 1,
        ),
      );

  @override
  Future<void> stop() => _recorder.stop();
}
