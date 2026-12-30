import 'package:air_remote/features/pairing/domain/entities/host_device.dart';

/// Boundary to the platform Bluetooth stack (BLE HID peripheral).
abstract interface class BluetoothDataSource {
  Stream<List<HostDevice>> scan();

  Future<String?> requestPairing(String address);

  Future<void> confirmPairing();

  Future<void> disconnect();

  Future<void> openBluetoothSettings();
}
