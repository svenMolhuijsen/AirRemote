import 'package:air_remote/core/connection/host_link.dart';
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

/// A laptop, desktop or TV that AirRemote can pair with, over Bluetooth or
/// the home network.
class HostDevice extends Equatable {
  const new({
    required this.address,
    required this.name,
    this.kind = HostKind.computer,
    this.paired = false,
    this.link = HostLink.bluetooth,
  });

  final String address;
  final String name;
  final HostKind kind;

  /// Whether the phone is already paired with it, so it connects without a
  /// code.
  final bool paired;

  /// How the phone reaches it. For [HostLink.wifi] the [address] is the
  /// host's network address.
  final HostLink link;

  @override
  List<Object> get props => [address, name, kind, paired, link];
}
