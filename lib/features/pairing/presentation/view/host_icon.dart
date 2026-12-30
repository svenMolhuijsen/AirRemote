import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The icon for a kind of host. A TV over Wi-Fi gets a screen that casts,
/// one over Bluetooth the classic set.
IconData hostIcon(HostDevice host) => switch (host.kind) {
  HostKind.computer => PhosphorIconsRegular.laptop,
  HostKind.tv when host.link == HostLink.wifi =>
    PhosphorIconsRegular.screencast,
  HostKind.tv => PhosphorIconsRegular.television,
  HostKind.phone => PhosphorIconsRegular.deviceMobile,
};
