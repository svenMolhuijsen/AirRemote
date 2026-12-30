import 'package:equatable/equatable.dart';

/// What kind of device a host is: it decides the icon and the mode a
/// connection starts in.
enum HostKind {
  computer,
  tv,
  phone;

  /// The kind with this [name]; a computer when it is unknown.
  static HostKind fromName(Object? name) =>
      values.asNameMap()[name] ?? HostKind.computer;
}

/// A laptop, desktop or TV that AirRemote can pair with over Bluetooth.
class HostDevice extends Equatable {
  const new({
    required this.address,
    required this.name,
    this.kind = HostKind.computer,
    this.paired = false,
  });

  final String address;
  final String name;
  final HostKind kind;

  /// Whether the phone is already paired with it, so it connects without a
  /// code.
  final bool paired;

  @override
  List<Object> get props => [address, name, kind, paired];
}
