import 'package:equatable/equatable.dart';

/// Angular velocity in rad/s around the device axes.
class GyroSample extends Equatable {
  const new({required this.x, required this.y, required this.z});

  final double x;
  final double y;
  final double z;

  @override
  List<Object> get props => [x, y, z];
}
