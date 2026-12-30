import 'package:equatable/equatable.dart';

/// What kind of device a host is: it decides the icon and the mode a
/// connection starts in.
enum HostKind { computer, tv }

/// A laptop, desktop or TV that AirRemote can pair with over Bluetooth.
class HostDevice extends Equatable {
  const new({
    required this.address,
    required this.name,
    this.kind = HostKind.computer,
  });

  final String address;
  final String name;
  final HostKind kind;

  @override
  List<Object> get props => [address, name, kind];
}
