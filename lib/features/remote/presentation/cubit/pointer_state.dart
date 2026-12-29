part of 'pointer_cubit.dart';

class PointerState extends Equatable {
  const new({
    this.sensitivity = 0.5,
    this.gyroActive = false,
    this.gyroPaused = false,
    this.selecting = false,
  });

  static const minSensitivity = 0.1;
  static const maxSensitivity = 3.0;

  /// [minSensitivity] (slow) to [maxSensitivity] (fast); 0.5 by default.
  final double sensitivity;
  final bool gyroActive;

  /// True while a finger is down in gyro mode; the pointer stands still.
  final bool gyroPaused;

  /// True while the left button is held for a selection in gyro mode.
  final bool selecting;

  PointerState copyWith({
    double? sensitivity,
    bool? gyroActive,
    bool? gyroPaused,
    bool? selecting,
  }) => PointerState(
    sensitivity: sensitivity ?? this.sensitivity,
    gyroActive: gyroActive ?? this.gyroActive,
    gyroPaused: gyroPaused ?? this.gyroPaused,
    selecting: selecting ?? this.selecting,
  );

  @override
  List<Object> get props => [sensitivity, gyroActive, gyroPaused, selecting];
}
