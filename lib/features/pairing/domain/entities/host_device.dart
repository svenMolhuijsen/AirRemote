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
    this.platform,
    this.model,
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

  /// The system a TV over Wi-Fi runs, such as `Google TV` or `Android TV`,
  /// once a connection has told.
  final String? platform;

  /// The maker and model a TV over Wi-Fi reports, such as `Google
  /// Chromecast`.
  final String? model;

  /// The clearest name for it: the system a Wi-Fi TV runs, else the name
  /// it goes by on the network or over Bluetooth.
  String get title => platform ?? name;

  /// This host with what a connection told about it.
  HostDevice describedAs({String? platform, String? model}) => HostDevice(
    address: address,
    name: name,
    kind: kind,
    paired: paired,
    link: link,
    platform: platform,
    model: model,
  );

  @override
  List<Object?> get props => [
    address,
    name,
    kind,
    paired,
    link,
    platform,
    model,
  ];
}
