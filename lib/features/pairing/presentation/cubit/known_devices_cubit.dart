import 'dart:async';

import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:air_remote/features/pairing/domain/usecases/load_known_devices.dart';
import 'package:air_remote/features/pairing/domain/usecases/save_known_devices.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

class KnownDevicesState extends Equatable {
  const new({this.devices = const [], this.loaded = false});

  /// The last used first.
  final List<KnownDevice> devices;

  /// False until the saved devices have been read.
  final bool loaded;

  /// The device used last, if any.
  KnownDevice? get last => devices.isEmpty ? null : devices.first;

  /// The name to show for [host]: the one the user gave it, else the
  /// clearest one it or an earlier connection gave.
  String nameOf(HostDevice host) {
    KnownDevice? known;
    for (final device in devices) {
      if (device.host.address == host.address) known = device;
    }
    return known?.label ?? host.platform ?? known?.host.platform ?? host.name;
  }

  @override
  List<Object> get props => [devices, loaded];
}

/// The devices on the start page. Every change is saved right away.
class KnownDevicesCubit extends Cubit<KnownDevicesState> {
  new({
    required LoadKnownDevices loadKnownDevices,
    required SaveKnownDevices saveKnownDevices,
    DateTime Function()? now,
  }) : _load = loadKnownDevices,
       _save = saveKnownDevices,
       _now = now ?? DateTime.now,
       super(const KnownDevicesState());

  final LoadKnownDevices _load;
  final SaveKnownDevices _save;
  final DateTime Function() _now;

  Future<void> load() async {
    final devices = await _load();
    emit(KnownDevicesState(devices: _sorted(devices), loaded: true));
  }

  /// A connection to [host]: add it, or move it to the front.
  void remember(HostDevice host) {
    final current = _find(host.address);
    _update([
      KnownDevice(
        host: HostDevice(
          address: host.address,
          name: host.name,
          kind: host.kind,
          link: host.link,
          paired: true,
          // A connection that did not tell keeps what an earlier one did.
          platform: host.platform ?? current?.host.platform,
          model: host.model ?? current?.host.model,
        ),
        lastUsed: _now(),
        label: current?.label,
      ),
      for (final device in state.devices)
        if (device.host.address != host.address) device,
    ]);
  }

  /// Gives a device the user's own name; an empty name puts the device's
  /// own name back.
  void rename(String address, String label) {
    final trimmed = label.trim();
    _update([
      for (final device in state.devices)
        if (device.host.address == address)
          KnownDevice(
            host: device.host,
            lastUsed: device.lastUsed,
            label: trimmed.isEmpty ? null : trimmed,
          )
        else
          device,
    ]);
  }

  void remove(String address) => _update([
    for (final device in state.devices)
      if (device.host.address != address) device,
  ]);

  KnownDevice? _find(String address) {
    for (final device in state.devices) {
      if (device.host.address == address) return device;
    }
    return null;
  }

  void _update(List<KnownDevice> devices) {
    final sorted = _sorted(devices);
    emit(KnownDevicesState(devices: sorted, loaded: state.loaded));
    unawaited(_save(sorted));
  }

  static List<KnownDevice> _sorted(List<KnownDevice> devices) =>
      [...devices]..sort((a, b) => b.lastUsed.compareTo(a.lastUsed));
}
