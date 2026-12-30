import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';

/// The tabs that make sense over a link, from the ones the user shows.
///
/// Over Wi-Fi a Google TV only takes remote keys and text: no pointer and no
/// gamepad, so the mouse and gamepad tabs go. The remote stays even when
/// the user hid it, so there is always a tab.
class ModesForLink {
  const new();

  /// What a Google TV over Wi-Fi can use.
  static const Set<RemoteMode> wifi = {RemoteMode.remote, RemoteMode.keyboard};

  List<RemoteMode> call(HostLink link, List<RemoteMode> visible) {
    if (link == HostLink.bluetooth) return visible;
    final usable = [
      for (final mode in visible)
        if (wifi.contains(mode)) mode,
    ];
    return usable.isEmpty ? const [RemoteMode.remote] : usable;
  }
}
