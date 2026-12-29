part of 'pointer_cubit.dart';

class PointerState extends Equatable {
  const new({
    this.sensitivity = 0.5,
    this.gyroActive = false,
    this.gyroPaused = false,
  });

  /// 0.1 (slow) to 1.0 (fast).
  final double sensitivity;
  final bool gyroActive;

  /// True while a finger is down in gyro mode; the pointer stands still.
  final bool gyroPaused;

  PointerState copyWith({
    double? sensitivity,
    bool? gyroActive,
    bool? gyroPaused,
  }) => PointerState(
    sensitivity: sensitivity ?? this.sensitivity,
    gyroActive: gyroActive ?? this.gyroActive,
    gyroPaused: gyroPaused ?? this.gyroPaused,
  );

  @override
  List<Object> get props => [sensitivity, gyroActive, gyroPaused];
}
