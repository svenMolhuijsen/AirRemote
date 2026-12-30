import 'package:air_remote/features/remote/domain/repositories/voice_repository.dart';
import 'package:air_remote/features/remote/domain/usecases/talk_to_tv.dart';
import 'package:bloc/bloc.dart';

/// Whether the TV listens to the phone now, or why it does not.
enum VoiceState { idle, listening, denied, unavailable }

/// Hold to talk: the TV's voice search listens to the phone's microphone
/// while the button is down.
class VoiceCubit extends Cubit<VoiceState> {
  new({required this._talk}) : super(VoiceState.idle);

  final TalkToTv _talk;
  bool _held = false;

  Future<void> hold() async {
    _held = true;
    final started = await _talk.start();
    emit(switch (started) {
      VoiceStart.listening => VoiceState.listening,
      VoiceStart.denied => VoiceState.denied,
      VoiceStart.unavailable => VoiceState.unavailable,
    });
    // Let go before the TV was ready: send what there is at once.
    if (!_held && started == VoiceStart.listening) await release();
  }

  Future<void> release() async {
    _held = false;
    if (state != VoiceState.listening) return;
    emit(VoiceState.idle);
    await _talk.stop();
  }
}
