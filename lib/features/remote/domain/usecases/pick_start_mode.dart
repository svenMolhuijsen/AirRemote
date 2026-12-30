import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';

/// The mode a connection starts in: the remote for a TV, the mouse for a
/// computer or phone, or the first mode shown when that one is hidden.
class PickStartMode {
  const new();

  RemoteMode call({required HostKind kind, required List<RemoteMode> visible}) {
    final preferred = switch (kind) {
      HostKind.tv => RemoteMode.remote,
      HostKind.computer || HostKind.phone => RemoteMode.pointer,
    };
    return visible.contains(preferred) ? preferred : visible.first;
  }
}
