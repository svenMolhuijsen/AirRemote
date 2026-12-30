import 'package:flutter/services.dart';

/// Dart side of the native `HidController` (Android `BluetoothHidDevice`).
class HidChannel {
  new({
    MethodChannel? methods,
    EventChannel? scanEvents,
    EventChannel? incomingEvents,
    EventChannel? droppedEvents,
  }) : _methods = methods ?? const MethodChannel('airremote/hid'),
       _scanEvents = scanEvents ?? const EventChannel('airremote/hid/scan'),
       _incomingEvents =
           incomingEvents ?? const EventChannel('airremote/hid/incoming'),
       _droppedEvents =
           droppedEvents ?? const EventChannel('airremote/hid/dropped');

  final MethodChannel _methods;
  final EventChannel _scanEvents;
  final EventChannel _incomingEvents;
  final EventChannel _droppedEvents;

  /// Asks for Bluetooth permissions and registers the phone as a HID device.
  Future<void> prepare() => _methods.invokeMethod<void>('prepare');

  /// Bonded and discovered hosts, as `{address, name, kind, paired}` maps.
  Stream<List<Map<String, Object>>> scan() {
    return _scanEvents.receiveBroadcastStream().map(
      (event) => [
        for (final item in event as List<Object?>)
          Map<String, Object>.from(item! as Map<Object?, Object?>),
      ],
    );
  }

  /// Starts bonding. Returns the passkey, or null when there is none to show
  /// (the laptop is already paired, or Android shows its own dialog).
  Future<String?> requestPairing(String address) =>
      _methods.invokeMethod<String>('requestPairing', {'address': address});

  /// Waits for bonding to finish and opens the HID connection.
  Future<void> confirmPairing() =>
      _methods.invokeMethod<void>('confirmPairing');

  Future<void> disconnect() => _methods.invokeMethod<void>('disconnect');

  /// Opens the phone's Bluetooth settings.
  Future<void> openBluetoothSettings() =>
      _methods.invokeMethod<void>('openBluetoothSettings');

  /// Makes the phone visible to laptops and TVs for a while, after a small
  /// system dialog. Returns the phone's Bluetooth name; throws when the
  /// user does not allow it.
  Future<String> makeVisible() async =>
      await _methods.invokeMethod<String>('makeVisible') ?? '';

  /// Hosts that connected by themselves, as `{address, name, kind, paired}`.
  Stream<Map<String, Object>> incoming() =>
      _incomingEvents.receiveBroadcastStream().map(
        (event) => Map<String, Object>.from(event! as Map<Object?, Object?>),
      );

  /// Addresses of hosts that closed a working connection themselves.
  Stream<String> dropped() =>
      _droppedEvents.receiveBroadcastStream().map((event) => event! as String);

  /// Returns false when no laptop is connected.
  Future<bool> sendReport(int id, Uint8List data) async =>
      await _methods.invokeMethod<bool>('sendReport', {
        'id': id,
        'data': data,
      }) ??
      false;
}
