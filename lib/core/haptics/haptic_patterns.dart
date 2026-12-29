import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Small, quiet patterns on top of una's [Haptics], so each action has its
/// own feel without being loud.
abstract final class HapticPatterns {
  /// Pause between the ticks of a double tick.
  static const doubleTickGap = Duration(milliseconds: 70);

  /// Pause between the two beats of [connected].
  static const connectedGap = Duration(milliseconds: 140);

  /// Finger travel per scroll detent, in logical pixels.
  static const scrollDetent = 24.0;

  /// Two quick ticks, "click-click", for a right click.
  static Future<void> rightClick(BuildContext context) async {
    Haptics.selection(context);
    await Future<void>.delayed(doubleTickGap);
    if (context.mounted) Haptics.selection(context);
  }

  /// A soft "da-dum" when the laptop connects.
  static Future<void> connected(BuildContext context) async {
    Haptics.impact(context);
    await Future<void>.delayed(connectedGap);
    if (context.mounted) Haptics.selection(context);
  }
}
