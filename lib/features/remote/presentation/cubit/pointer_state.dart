part of 'pointer_cubit.dart';

class PointerState extends Equatable {
  const new({
    this.sensitivity = 0.5,
    this.gyroActive = false,
    this.selecting = false,
  });

  static const minSensitivity = 0.1;
  static const maxSensitivity = 3.0;

  /// [minSensitivity] (slow) to [maxSensitivity] (fast); 0.5 by default.
  final double sensitivity;
  final bool gyroActive;

  /// True while the left button is held for a selection.
  final bool selecting;

  PointerState copyWith({
    double? sensitivity,
    bool? gyroActive,
    bool? selecting,
  }) => PointerState(
    sensitivity: sensitivity ?? this.sensitivity,
    gyroActive: gyroActive ?? this.gyroActive,
    selecting: selecting ?? this.selecting,
  );

  @override
  List<Object> get props => [sensitivity, gyroActive, selecting];
}
