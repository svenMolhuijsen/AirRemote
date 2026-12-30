import 'dart:async';

import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/host_icon.dart';
import 'package:air_remote/features/pairing/presentation/view/rename_device_dialog.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// A known device on the start page: a tap connects, a long press renames
/// or removes it.
class DeviceTile extends StatelessWidget {
  const new({required this.device, required this.last, super.key});

  final KnownDevice device;

  /// The device used last, which is marked.
  final bool last;

  Future<void> _manage(BuildContext context) async {
    final l10n = context.l10n;
    final devices = context.read<KnownDevicesCubit>();
    Haptics.impact(context, HapticImpact.medium);
    final action = await showUnaActionSheet<_TileAction>(
      context: context,
      title: Text(device.name),
      actions: [
        UnaActionSheetAction(
          value: _TileAction.rename,
          icon: const PhosphorIcon(PhosphorIconsRegular.pencilSimple),
          label: Text(l10n.renameDevice),
        ),
        UnaActionSheetAction(
          value: _TileAction.remove,
          destructive: true,
          icon: const PhosphorIcon(PhosphorIconsRegular.trash),
          label: Text(l10n.removeDevice),
        ),
      ],
    );
    if (!context.mounted) return;
    switch (action) {
      case _TileAction.rename:
        final label = await showUnaDialog<String>(
          context: context,
          builder: (_) => RenameDeviceDialog(name: device.name),
        );
        if (label != null) devices.rename(device.host.address, label);
      case _TileAction.remove:
        devices.remove(device.host.address);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final kind = switch (device.host.kind) {
      HostKind.computer => l10n.kindComputer,
      // A TV over Wi-Fi says what it is.
      HostKind.tv => device.host.model ?? l10n.kindTv,
      HostKind.phone => l10n.kindPhone,
    };

    return GestureDetector(
      onLongPress: () => unawaited(_manage(context)),
      child: UnaCard(
        selected: last,
        semanticLabel: device.name,
        onTap: () {
          Haptics.impact(context);
          context.read<ConnectionBloc>().add(ConnectionRequested(device.host));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            UnaIconTile(
              size: 48,
              iconSize: 26,
              icon: PhosphorIcon(hostIcon(device.host)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.large,
                ),
                Text(last ? l10n.lastUsed : kind, style: theme.textTheme.muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _TileAction { rename, remove }
