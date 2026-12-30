import 'package:air_remote/core/ui/press_key.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/media_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/seek_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/remote_rocker.dart';
import 'package:air_remote/features/remote/presentation/widgets/seek_banner.dart';
import 'package:air_remote/features/remote/presentation/widgets/tv_apps_sheet.dart';
import 'package:air_remote/features/remote/presentation/widgets/voice_button.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// A TV-style remote, held upright: Back, Home and Mute on top, a round D-pad
/// with OK in the middle, the volume rocker and the media keys below. The
/// seek keys spool; held for three seconds they skip a track.
///
/// The D-pad sends the arrow keys, OK is Enter and Back is Escape, which
/// work in video players, slides and menus. The media keys are HID
/// consumer controls, so they act like a keyboard's media keys; volume
/// repeats while held.
class RemoteControlPanel extends StatelessWidget {
  const new({this.apps = false, super.key});

  /// Whether to show the row of streaming apps: only a Google TV over Wi-Fi
  /// can open them.
  final bool apps;

  /// The diameter of the D-pad.
  static const pad = 260.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = UnaTheme.of(context).colorScheme;
    final keys = context.read<KeyboardCubit>();
    final media = context.read<MediaCubit>();

    Widget arrow(IconData icon, SpecialKey key, Alignment where) => Align(
      alignment: where,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: RemoteButton(
          size: 64,
          semanticLabel: key.name,
          // Held down, an arrow keeps moving through a list, like a remote,
          // with a tick for every step.
          onHoldStart: () => keys.holdKey(
            key,
            onRepeat: () {
              if (context.mounted) Haptics.selection(context);
            },
          ),
          onHoldEnd: keys.releaseKey,
          child: Icon(icon, size: 28),
        ),
      ),
    );

    final dpad = SizedBox.square(
      dimension: pad,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.muted,
          border: Border.all(color: scheme.border),
        ),
        child: Stack(
          children: [
            arrow(
              PhosphorIconsBold.caretUp,
              SpecialKey.arrowUp,
              Alignment.topCenter,
            ),
            arrow(
              PhosphorIconsBold.caretDown,
              SpecialKey.arrowDown,
              Alignment.bottomCenter,
            ),
            arrow(
              PhosphorIconsBold.caretLeft,
              SpecialKey.arrowLeft,
              Alignment.centerLeft,
            ),
            arrow(
              PhosphorIconsBold.caretRight,
              SpecialKey.arrowRight,
              Alignment.centerRight,
            ),
            Center(
              child: RemoteButton(
                size: 96,
                primary: true,
                onPressed: () => keys.pressKey(SpecialKey.enter),
                child: Text(l10n.remoteOk),
              ),
            ),
          ],
        ),
      ),
    );

    Widget mediaKey(
      IconData icon,
      MediaKey key, {
      double size = 64,
      bool primary = false,
    }) => RemoteButton(
      size: size,
      primary: primary,
      semanticLabel: key.name,
      onPressed: () => media.press(key),
      child: Icon(icon, size: size * .4),
    );

    // A press spools; held for three seconds it skips a track.
    final seek = context.read<SeekCubit>();
    Widget seekKey(IconData icon, SeekDirection direction) => RemoteButton(
      size: 48,
      semanticLabel: direction.name,
      onHoldStart: () => seek.start(direction),
      onHoldEnd: seek.end,
      child: Icon(icon, size: 26),
    );

    // Volume and channel repeat while held, like a real remote.
    Widget holdKey(IconData icon, MediaKey key) => RemoteButton(
      size: 64,
      semanticLabel: key.name,
      onHoldStart: () => media.hold(key),
      onHoldEnd: media.release,
      child: Icon(icon, size: 26),
    );

    final volume = RemoteRocker(
      up: holdKey(PhosphorIconsBold.plus, MediaKey.volumeUp),
      label: const Icon(PhosphorIconsRegular.speakerHigh),
      down: holdKey(PhosphorIconsBold.minus, MediaKey.volumeDown),
    );

    final channel = RemoteRocker(
      up: holdKey(PhosphorIconsBold.caretDoubleUp, MediaKey.channelUp),
      label: Text(l10n.remoteChannel),
      down: holdKey(PhosphorIconsBold.caretDoubleDown, MediaKey.channelDown),
    );

    final remote = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 28,
      children: [
        // The source and the assistant left and in the middle; off (or
        // sleep) on its own on the right, like on a real remote.
        SizedBox(
          width: pad,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              mediaKey(
                PhosphorIconsBold.arrowSquareIn,
                MediaKey.input,
                size: 48,
              ),
              mediaKey(PhosphorIconsBold.power, MediaKey.power, size: 48),
            ],
          ),
        ),
        SizedBox(
          width: pad,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RemoteButton(
                size: 56,
                semanticLabel: l10n.remoteBack,
                onPressed: () => keys.pressKey(SpecialKey.escape),
                child: const Icon(PhosphorIconsBold.arrowUUpLeft, size: 24),
              ),
              RemoteButton(
                size: 64,
                semanticLabel: l10n.remoteHome,
                onPressed: () => media.press(MediaKey.home),
                child: const Icon(PhosphorIconsBold.house, size: 26),
              ),
              mediaKey(PhosphorIconsBold.speakerSlash, MediaKey.mute, size: 56),
            ],
          ),
        ),
        dpad,
        // The TV's own menus.
        SizedBox(
          width: pad,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              mediaKey(
                PhosphorIconsBold.magnifyingGlass,
                MediaKey.search,
                size: 48,
              ),
              mediaKey(PhosphorIconsBold.listBullets, MediaKey.guide, size: 48),
              mediaKey(PhosphorIconsBold.gear, MediaKey.settings, size: 48),
              if (apps)
                TvAppsButton(
                  child: (open) => RemoteButton(
                    size: 48,
                    semanticLabel: l10n.tvAppsTitle,
                    onPressed: open,
                    child: const Icon(PhosphorIconsBold.squaresFour, size: 20),
                  ),
                ),
            ],
          ),
        ),
        // Volume and channel sit well apart from the playback keys, so a
        // thumb on a rocker doesn't land on play or seek.
        SizedBox(
          width: pad + 112,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              volume,
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  // The assistant, big in the middle: over Wi-Fi the TV hears
                  // the phone while it is held, over Bluetooth it presses
                  // Search.
                  if (apps)
                    const VoiceButton(size: 76)
                  else
                    mediaKey(
                      PhosphorIconsBold.microphone,
                      MediaKey.search,
                      size: 76,
                      primary: true,
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      seekKey(PhosphorIconsFill.rewind, SeekDirection.back),
                      mediaKey(
                        PhosphorIconsFill.playPause,
                        MediaKey.playPause,
                        size: 56,
                      ),
                      seekKey(
                        PhosphorIconsFill.fastForward,
                        SeekDirection.forward,
                      ),
                    ],
                  ),
                ],
              ),
              channel,
            ],
          ),
        ),
      ],
    );

    return Stack(
      children: [
        Center(child: FittedBox(child: remote)),
        const Positioned(top: 0, left: 0, right: 0, child: SeekBanner()),
      ],
    );
  }
}

/// A round remote button: ticks and springs in under the finger and fires
/// [onPressed] when the finger lifts on it. A cancelled touch does nothing.
class RemoteButton extends StatefulWidget {
  const new({
    required this.child,
    required this.size,
    this.onPressed,
    this.onHoldStart,
    this.onHoldEnd,
    this.primary = false,
    this.semanticLabel,
    super.key,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;
  final Widget child;
  final double size;
  final bool primary;
  final String? semanticLabel;

  @override
  State<RemoteButton> createState() => _RemoteButtonState();
}

class _RemoteButtonState extends State<RemoteButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final Color fill;
    final Color foreground;
    if (widget.primary) {
      fill = _down ? scheme.primary.withValues(alpha: .8) : scheme.primary;
      foreground = scheme.primaryForeground;
    } else {
      fill = _down ? scheme.primary : scheme.card;
      foreground = _down ? scheme.primaryForeground : scheme.foreground;
    }

    return PressKey(
      pressed: _down,
      fill: fill,
      foreground: foreground,
      border: scheme.border,
      circle: true,
      width: widget.size,
      height: widget.size,
      semanticLabel: widget.semanticLabel,
      onDown: () {
        setState(() => _down = true);
        widget.onHoldStart?.call();
      },
      onUp: () {
        setState(() => _down = false);
        widget.onHoldEnd?.call();
        widget.onPressed?.call();
      },
      onCancel: () {
        setState(() => _down = false);
        widget.onHoldEnd?.call();
      },
      child: widget.child,
    );
  }
}
