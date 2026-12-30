import 'package:flutter/services.dart';

/// Dart side of the native `HidController` (Android `BluetoothHidDevice`).
class HidChannel {
  new({MethodChannel? methods, EventChannel? scanEvents})
    : _methods = methods ?? const MethodChannel('airremote/hid'),
      _scanEvents = scanEvents ?? const EventChannel('airremote/hid/scan');

  final MethodChannel _methods;
  final EventChannel _scanEvents;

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

  /// Returns false when no laptop is connected.
  Future<bool> sendReport(int id, Uint8List data) async =>
      await _methods.invokeMethod<bool>('sendReport', {
        'id': id,
        'data': data,
      }) ??
      false;
}
