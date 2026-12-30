import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/usecases/send_keyboard_input.dart';
import 'package:bloc/bloc.dart';

/// State is the set of sticky modifiers that apply to the next key press.
///
/// A key can be held, like an arrow on a TV remote: [holdKey] sends it at
/// once, then again after [repeatDelay] and every [repeatInterval] until
/// [releaseKey].
class KeyboardCubit extends Cubit<Set<KeyModifier>> {
  new({required SendKeyboardInput sendKeyboardInput})
    : _send = sendKeyboardInput,
      super(const {});

  final SendKeyboardInput _send;
  Timer? _repeat;

  static const repeatDelay = Duration(milliseconds: 400);
  static const repeatInterval = Duration(milliseconds: 150);

  void toggleModifier(KeyModifier modifier) {
    final next = {...state};
    if (!next.remove(modifier)) next.add(modifier);
    emit(next);
  }

  void pressKey(SpecialKey key) {
    unawaited(_send.key(key, modifiers: state));
    emit(const {});
  }

  /// Holds [key]; [onRepeat] runs with each repeated press, so the finger
  /// feels every step it moves.
  void holdKey(SpecialKey key, {void Function()? onRepeat}) {
    _repeat?.cancel();
    pressKey(key);
    void repeat() {
      pressKey(key);
      onRepeat?.call();
    }

    _repeat = Timer(repeatDelay, () {
      repeat();
      _repeat = Timer.periodic(repeatInterval, (_) => repeat());
    });
  }

  void releaseKey() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  Future<void> close() async {
    releaseKey();
    await super.close();
  }

  /// Sends the difference between two versions of the text field content.
  void onTextChanged(String previous, String next) {
    if (next.startsWith(previous)) {
      unawaited(_send.text(next.substring(previous.length)));
      return;
    }
    var common = 0;
    while (common < previous.length &&
        common < next.length &&
        previous[common] == next[common]) {
      common++;
    }
    for (var i = 0; i < previous.length - common; i++) {
      unawaited(_send.key(SpecialKey.backspace));
    }
    if (next.length > common) {
      unawaited(_send.text(next.substring(common)));
    }
  }
}
