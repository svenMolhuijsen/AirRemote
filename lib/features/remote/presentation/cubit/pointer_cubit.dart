import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/gyro_sample.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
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

  void setSensitivity(double value) => emit(
    state.copyWith(
      sensitivity: value.clamp(
        PointerState.minSensitivity,
        PointerState.maxSensitivity,
      ),
    ),
  );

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
      if (state.gyroPaused) return;
      final gain = gyroGain * state.sensitivity;
      unawaited(_send.move(-sample.z * gain, -sample.x * gain));
    });
  }

  Future<void> stopGyro() async {
    await _gyro?.cancel();
    _gyro = null;
    if (state.selecting) unawaited(_send.release(PointerButton.left));
    emit(
      state.copyWith(gyroActive: false, gyroPaused: false, selecting: false),
    );
  }

  /// Holds the pointer still while a finger is on the screen, so a click
  /// lands where the pointer was.
  void pauseGyro() => emit(state.copyWith(gyroPaused: true));

  void resumeGyro() => emit(state.copyWith(gyroPaused: false));

  /// Holds the left button down and lets the gyro move the pointer, to
  /// select text or drag files.
  void beginSelection() {
    unawaited(_send.press(PointerButton.left));
    emit(state.copyWith(selecting: true, gyroPaused: false));
  }

  /// Lets go of the left button. Does nothing when no selection is running.
  void endSelection() {
    if (!state.selecting) return;
    unawaited(_send.release(PointerButton.left));
    emit(state.copyWith(selecting: false, gyroPaused: false));
  }

  @override
  Future<void> close() async {
    await _gyro?.cancel();
    await super.close();
  }
}
