import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The tile after the known devices that finds new ones.
class AddDeviceTile extends StatelessWidget {
  const new({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: theme.radius,
          border: Border.all(color: theme.colorScheme.border),
        ),
        child: Center(
          child: UnaRow(
            gap: GapSize.sm,
            mainAxisSize: MainAxisSize.min,
            children: [
              UnaIconTile(
                size: 32,
                iconSize: 18,
                backgroundColor: theme.colorScheme.muted,
                foregroundColor: theme.colorScheme.mutedForeground,
                borderRadius: theme.radii.full,
                icon: const PhosphorIcon(PhosphorIconsRegular.plus),
              ),
              Text(context.l10n.addDevice, style: theme.textTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}
