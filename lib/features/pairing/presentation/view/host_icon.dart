import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The icon for a kind of host.
IconData hostIcon(HostDevice host) => switch (host.kind) {
  HostKind.computer => PhosphorIconsRegular.laptop,
  HostKind.tv => PhosphorIconsRegular.television,
  HostKind.phone => PhosphorIconsRegular.deviceMobile,
};
