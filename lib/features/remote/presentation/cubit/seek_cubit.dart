import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/usecases/send_media_input.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

enum SeekDirection { forward, back }

class SeekState extends Equatable {
  const new({this.direction, this.skipped = false});

  /// The way a seek key is held, null while none is.
  final SeekDirection? direction;

  /// True once the key was held long enough to skip to the next or the
  /// previous track.
  final bool skipped;

  @override
  List<Object?> get props => [direction, skipped];
}

/// The seek keys of the remote. A press spools forward or back; held for
/// [holdToSkip] it skips to the next or the previous track instead.
class SeekCubit extends Cubit<SeekState> {
  new({required SendMediaInput sendMediaInput})
    : _send = sendMediaInput,
      super(const SeekState());

  static const holdToSkip = Duration(seconds: 3);

  final SendMediaInput _send;
  Timer? _hold;

  void start(SeekDirection direction) {
    _hold?.cancel();
    emit(SeekState(direction: direction));
    unawaited(
      _send(
        direction == SeekDirection.forward
            ? MediaKey.fastForward
            : MediaKey.rewind,
      ),
    );
    _hold = Timer(holdToSkip, () {
      unawaited(
        _send(
          direction == SeekDirection.forward
              ? MediaKey.next
              : MediaKey.previous,
        ),
      );
      emit(SeekState(direction: direction, skipped: true));
    });
  }

  void end() {
    _hold?.cancel();
    _hold = null;
    emit(const SeekState());
  }

  @override
  Future<void> close() async {
    _hold?.cancel();
    await super.close();
  }
}
