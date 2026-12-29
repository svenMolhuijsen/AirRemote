import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/usecases/send_media_input.dart';
import 'package:bloc/bloc.dart';

/// Sends media keys. The state is the last key pressed, null before any.
class MediaCubit extends Cubit<MediaKey?> {
  new({required SendMediaInput sendMediaInput})
    : _send = sendMediaInput,
      super(null);

  final SendMediaInput _send;

  void press(MediaKey key) {
    emit(key);
    unawaited(_send(key));
  }
}
