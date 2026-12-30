import 'dart:async';

import 'package:air_remote/core/googletv/google_tv_client.dart';
import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/remote/data/datasources/microphone.dart';
import 'package:air_remote/features/remote/domain/entities/voice_start.dart';
import 'package:air_remote/features/remote/domain/repositories/voice_repository.dart';

/// Streams the phone's microphone to the Google TV's voice search.
class VoiceRepositoryImpl implements VoiceRepository {
  new({required this._microphone, this._link});

  final Microphone _microphone;
  final GoogleTvLink? _link;

  GoogleTvVoice? _voice;
  StreamSubscription<List<int>>? _audio;

  @override
  Future<VoiceStart> start() async {
    final link = _link;
    if (link == null || !link.isConnected) return VoiceStart.unavailable;
    if (!await _microphone.allow()) return VoiceStart.denied;
    final GoogleTvVoice voice;
    try {
      final opened = await link.startVoice();
      if (opened == null) return VoiceStart.unavailable;
      voice = opened;
    } on Object {
      return VoiceStart.unavailable;
    }
    _voice = voice;
    final pcm = await _microphone.start(sampleRate: GoogleTvVoice.sampleRate);
    _audio = pcm.listen((chunk) => unawaited(voice.add(chunk)));
    return VoiceStart.listening;
  }

  @override
  Future<void> stop() async {
    final voice = _voice;
    _voice = null;
    await _audio?.cancel();
    _audio = null;
    if (voice == null) return;
    await _microphone.stop();
    await voice.close();
  }
}
