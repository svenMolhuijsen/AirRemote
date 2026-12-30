import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/usecases/send_media_input.dart';
import 'package:bloc/bloc.dart';

/// Sends media keys. The state is the last key pressed, null before any.
///
/// A key can also be held, as on a real remote: [hold] sends it at once,
/// then again after [repeatDelay] and every [repeatInterval] until
/// [release].
class MediaCubit extends Cubit<MediaKey?> {
  new({required SendMediaInput sendMediaInput})
    : _send = sendMediaInput,
      super(null);

  static const repeatDelay = Duration(milliseconds: 400);
  static const repeatInterval = Duration(milliseconds: 120);

  final SendMediaInput _send;
  Timer? _repeat;

  void press(MediaKey key) {
    emit(key);
    unawaited(_send(key));
  }

  void hold(MediaKey key) {
    _repeat?.cancel();
    press(key);
    _repeat = Timer(repeatDelay, () {
      press(key);
      _repeat = Timer.periodic(repeatInterval, (_) => press(key));
    });
  }

  void release() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  Future<void> close() async {
    release();
    await super.close();
  }
}
