import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/gyro_sample.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_sensitivity.dart';
import 'package:air_remote/features/remote/domain/usecases/send_pointer_input.dart';
import 'package:air_remote/features/remote/domain/usecases/watch_gyroscope.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'pointer_state.dart';

/// Drives the mouse pointer from the trackpad or from the gyroscope.
class PointerCubit extends Cubit<PointerState> {
  new({
    required SendPointerInput sendPointerInput,
    required this._watchGyroscope,
  }) : _send = sendPointerInput,
       super(const PointerState());

  /// Pixels per sample per rad/s at sensitivity 1.0.
  static const gyroGain = 48.0;

  /// Trackpad drag multiplier at sensitivity 1.0.
  static const trackpadGain = 3.0;

  final SendPointerInput _send;
  final WatchGyroscope _watchGyroscope;
  StreamSubscription<GyroSample>? _gyro;

  /// Whether the mouse is on screen. The gyro only runs while it is.
  bool _shown = false;

  /// Whether the gyro should run now.
  bool get _wanted => _shown && state.gyroEnabled && !state.gyroPaused;

  /// The mouse came on screen: start the gyro when it is switched on.
  Future<void> show() async {
    _shown = true;
    if (_wanted) await startGyro();
  }

  /// The mouse left the screen: stop the gyro and end a pause.
  Future<void> hide() async {
    _shown = false;
    await stopGyro();
    if (state.gyroPaused) emit(state.copyWith(gyroPaused: false));
  }

  /// Pauses the air mouse for now, or resumes it, without touching the
  /// setting.
  Future<void> setGyroPaused({required bool paused}) async {
    emit(state.copyWith(gyroPaused: paused));
    if (paused) {
      await stopGyro();
    } else if (_wanted && !state.gyroActive) {
      await startGyro();
    }
  }

  /// Takes over the user's mouse settings.
  Future<void> applySettings({
    required double sensitivity,
    required bool gyroEnabled,
  }) async {
    setSensitivity(sensitivity);
    await setGyroEnabled(enabled: gyroEnabled);
  }

  void setSensitivity(double value) =>
      emit(state.copyWith(sensitivity: PointerSensitivity.clamp(value)));

  void dragBy(double dx, double dy) {
    final gain = trackpadGain * state.sensitivity * 2;
    unawaited(_send.move(dx * gain, dy * gain));
  }

  void scrollBy(double dx, double dy) => unawaited(_send.scroll(dx, dy));

  void click(PointerButton button) => unawaited(_send.click(button));

  /// Starts moving the pointer with the phone, held like a TV remote:
  /// yaw (z) moves it sideways, pitch (x) moves it up and down.
  Future<void> startGyro() async {
    await _gyro?.cancel();
    emit(state.copyWith(gyroActive: true));
    _gyro = _watchGyroscope().listen((sample) {
      final gain = gyroGain * state.sensitivity;
      unawaited(_send.move(-sample.z * gain, -sample.x * gain));
    });
  }

  /// The air mouse setting. Turned on, the gyro starts only while the
  /// mouse is on screen and not paused; turned off, a pause ends too.
  Future<void> setGyroEnabled({required bool enabled}) async {
    emit(
      state.copyWith(
        gyroEnabled: enabled,
        gyroPaused: enabled && state.gyroPaused,
      ),
    );
    if (!enabled) {
      await stopGyro();
    } else if (_wanted && !state.gyroActive) {
      await startGyro();
    }
  }

  Future<void> stopGyro() async {
    await _gyro?.cancel();
    _gyro = null;
    if (state.selecting) unawaited(_send.release(PointerButton.left));
    emit(state.copyWith(gyroActive: false, selecting: false));
  }

  /// Holds the left button down while the finger and the gyro move the
  /// pointer, to select text or drag files.
  void beginSelection() {
    unawaited(_send.press(PointerButton.left));
    emit(state.copyWith(selecting: true));
  }

  /// Lets go of the left button. Does nothing when no selection is running.
  void endSelection() {
    if (!state.selecting) return;
    unawaited(_send.release(PointerButton.left));
    emit(state.copyWith(selecting: false));
  }

  @override
  Future<void> close() async {
    await _gyro?.cancel();
    await super.close();
  }
}
