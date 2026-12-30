/// How the phone reaches a host.
enum HostLink {
  /// As a Bluetooth keyboard, mouse and gamepad.
  bluetooth,

  /// Over the home network, through the host's own remote protocol (the
  /// Google TV remote service).
  wifi;

  /// The link with this [name]; Bluetooth when it is unknown, which is what
  /// every device saved before Wi-Fi existed used.
  static HostLink fromName(Object? name) =>
      values.asNameMap()[name] ?? HostLink.bluetooth;
}

/// The link the phone is connected over right now, if any.
///
/// The pairing side sets it when a connection starts and ends; the input
/// side reads it to send each key the right way.
class ActiveLink {
  HostLink? value;
}
