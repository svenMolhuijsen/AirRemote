part of 'pointer_cubit.dart';

class PointerState extends Equatable {
  const new({
    this.sensitivity = 0.5,
    this.gyroActive = false,
    this.gyroEnabled = true,
    this.gyroPaused = false,
    this.selecting = false,
  });

  static const minSensitivity = 0.1;
  static const maxSensitivity = 3.0;

  /// [minSensitivity] (slow) to [maxSensitivity] (fast); 0.5 by default.
  final double sensitivity;
  final bool gyroActive;

  /// The air mouse setting: whether the pointer moves with the phone.
  final bool gyroEnabled;

  /// A short break from the air mouse on the mouse screen. It ends when the
  /// mouse leaves the screen; the setting stays as it is.
  final bool gyroPaused;

  /// True while the left button is held for a selection.
  final bool selecting;

  PointerState copyWith({
    double? sensitivity,
    bool? gyroActive,
    bool? gyroEnabled,
    bool? gyroPaused,
    bool? selecting,
  }) => PointerState(
    sensitivity: sensitivity ?? this.sensitivity,
    gyroActive: gyroActive ?? this.gyroActive,
    gyroEnabled: gyroEnabled ?? this.gyroEnabled,
    gyroPaused: gyroPaused ?? this.gyroPaused,
    selecting: selecting ?? this.selecting,
  );

  @override
  List<Object> get props => [
    sensitivity,
    gyroActive,
    gyroEnabled,
    gyroPaused,
    selecting,
  ];
}
