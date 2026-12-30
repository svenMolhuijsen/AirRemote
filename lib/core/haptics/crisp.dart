import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The crisp feels the phone plays beyond una's [Haptics]: each is one or
/// two 20 ms vibrator primitives, never a buzz.
///
/// Una's own [Haptics.selection] and [Haptics.impact] are crisp as well:
/// the Android side answers them with the same primitives. These add the
/// feels una has no call for. Like una's, they stay silent when haptics
/// are off in the settings.
abstract final class Crisp {
  static const _channel = MethodChannel('airremote/haptics');

  /// Two quick ticks, for a right click.
  static void double(BuildContext context) => _play(context, 'DOUBLE');

  /// A click and a lighter tick, for something that worked.
  static void confirm(BuildContext context) => _play(context, 'CONFIRM');

  /// Two low ticks, for something that did not work.
  static void reject(BuildContext context) => _play(context, 'REJECT');

  /// A firm click with a low tail, for a long press.
  static void heavy(BuildContext context) => _play(context, 'HEAVY');

  static void _play(BuildContext context, String feel) {
    if (!Haptics.enabledOf(context)) return;
    unawaited(
      _channel
          .invokeMethod<void>('play', feel)
          // No native side (tests, the fake flavor): nothing to feel.
          .catchError((Object _) {}),
    );
  }
}

/// Gives a button's [action] the app's tap: a light, crisp click before
/// it runs. Null stays null, so a disabled button stays disabled.
VoidCallback? withTap(BuildContext context, VoidCallback? action) =>
    action == null
    ? null
    : () {
        Haptics.impact(context);
        action();
      };
