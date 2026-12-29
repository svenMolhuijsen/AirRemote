import 'package:equatable/equatable.dart';

/// A laptop or desktop that AirRemote can pair with over Bluetooth.
class HostDevice extends Equatable {
  const new({required this.address, required this.name});

  final String address;
  final String name;

  @override
  List<Object> get props => [address, name];
}
