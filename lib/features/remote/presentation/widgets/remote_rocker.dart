import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Two keys stacked in one long pill with a label between them, like the
/// volume and channel rockers of a TV remote.
class RemoteRocker extends StatelessWidget {
  const new({
    required this.up,
    required this.label,
    required this.down,
    super.key,
  });

  /// The upper key: louder, or the next channel.
  final Widget up;

  /// What the rocker does, for example a speaker icon or "CH".
  final Widget label;

  /// The lower key.
  final Widget down;

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.muted,
        borderRadius: const BorderRadius.all(Radius.circular(40)),
        border: Border.all(color: scheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            up,
            IconTheme.merge(
              data: IconThemeData(size: 18, color: scheme.mutedForeground),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.mutedForeground,
                ),
                child: SizedBox(height: 18, child: Center(child: label)),
              ),
            ),
            down,
          ],
        ),
      ),
    );
  }
}
