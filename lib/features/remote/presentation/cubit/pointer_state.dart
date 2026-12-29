part of 'pointer_cubit.dart';

class PointerState extends Equatable {
  const new({this.sensitivity = 0.5, this.gyroActive = false});

  /// 0.1 (slow) to 1.0 (fast).
  final double sensitivity;
  final bool gyroActive;

  PointerState copyWith({double? sensitivity, bool? gyroActive}) =>
      PointerState(
        sensitivity: sensitivity ?? this.sensitivity,
        gyroActive: gyroActive ?? this.gyroActive,
      );

  @override
  List<Object> get props => [sensitivity, gyroActive];
}
