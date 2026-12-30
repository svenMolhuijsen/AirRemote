import 'dart:async';

import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/core/haptics/crisp.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/domain/usecases/modes_for_link.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/tv_typing_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/keyboard_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/remote_control_panel.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/features/settings/presentation/view/settings_page.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The connected remote: the modes the user keeps side by side on one
/// strip, and the mode bar above them.
///
/// The strip moves with the bar's pill. A tap slides it on the same spring
/// as the pill; a finger dragged along the bar takes it along live, and on
/// release it springs to the chosen mode. The strip itself does not swipe,
/// so drags on the mouse surface stay drags.
class RemotePage extends StatefulWidget {
  const new({
    required this.hostName,
    this.link = HostLink.bluetooth,
    super.key,
  });

  final String hostName;

  /// How the phone reaches the host; it decides which tabs make sense.
  final HostLink link;

  @override
  State<RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends State<RemotePage> {
  late final PageController _pages = PageController(
    initialPage: _modes.indexOf(context.read<RemoteModeCubit>().state),
  );

  /// Where a finger went down on the bar, while it is there.
  double? _dragStart;
  bool _dragging = false;

  List<RemoteMode> get _modes => const ModesForLink()(
    widget.link,
    context.read<SettingsCubit>().state.settings.visibleModes,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _slideTo(RemoteMode mode) async {
    final index = _modes.indexOf(mode);
    if (!_pages.hasClients || index < 0) return;
    final spring = UnaTheme.of(context).motion.snappy;
    if (spring.isInstant) {
      _pages.jumpToPage(index);
      return;
    }
    await _pages.animateToPage(
      index,
      duration: spring.settleDuration,
      curve: MotionSpringCurve(spring),
    );
  }

  /// Follows a finger on the bar: its position over the tabs is the
  /// position of the strip.
  void _follow(PointerMoveEvent event, double barWidth) {
    final start = _dragStart;
    if (start == null || !_pages.hasClients) return;
    if (!_dragging && (event.localPosition.dx - start).abs() < kTouchSlop) {
      return;
    }
    _dragging = true;
    final tabs = _modes.length;
    final page = (event.localPosition.dx / barWidth * tabs - .5).clamp(
      0.0,
      tabs - 1.0,
    );
    _pages.jumpTo(page * _pages.position.viewportDimension);
  }

  void _release() {
    _dragStart = null;
    if (!_dragging) return;
    _dragging = false;
    // The bar has chosen by now; spring to it.
    unawaited(_slideTo(context.read<RemoteModeCubit>().state));
  }

  /// The mode to go back to when the TV's keyboard closes again, if the
  /// remote switched to the keyboard for it.
  RemoteMode? _beforeTyping;

  /// A text field on the TV took the focus: show the keyboard tab, and go
  /// back to where the user was when the field lets go.
  void _followTyping(bool typing) {
    final modes = context.read<RemoteModeCubit>();
    final mode = modes.state;
    if (typing) {
      if (mode == RemoteMode.keyboard ||
          !_modes.contains(RemoteMode.keyboard)) {
        return;
      }
      _beforeTyping = mode;
      modes.select(RemoteMode.keyboard);
    } else {
      final back = _beforeTyping;
      _beforeTyping = null;
      if (back != null && mode == RemoteMode.keyboard) modes.select(back);
    }
  }

  /// Ends the connection; the start page follows it.
  void _leave() =>
      context.read<ConnectionBloc>().add(const DisconnectionRequested());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mode = context.watch<RemoteModeCubit>().state;
    final modes = const ModesForLink()(
      widget.link,
      context.select<SettingsCubit, List<RemoteMode>>(
        (cubit) => cubit.state.settings.visibleModes,
      ),
    );

    UnaTab<RemoteMode> tab(RemoteMode value, IconData icon, String label) =>
        UnaTab(
          value: value,
          semanticLabel: label,
          tooltip: label,
          child: PhosphorIcon(icon),
        );

    final tabs = {
      RemoteMode.gamepad: tab(
        RemoteMode.gamepad,
        PhosphorIconsRegular.gameController,
        l10n.modeGamepad,
      ),
      RemoteMode.remote: tab(
        RemoteMode.remote,
        PhosphorIconsRegular.television,
        l10n.modeRemote,
      ),
      RemoteMode.pointer: tab(
        RemoteMode.pointer,
        PhosphorIconsRegular.cursor,
        l10n.modePointer,
      ),
      RemoteMode.keyboard: tab(
        RemoteMode.keyboard,
        PhosphorIconsRegular.keyboard,
        l10n.modeKeyboard,
      ),
    };

    Widget panel(RemoteMode value) => switch (value) {
      RemoteMode.gamepad => const GamepadPanel(),
      RemoteMode.remote => RemoteControlPanel(
        apps: widget.link == HostLink.wifi,
      ),
      RemoteMode.pointer => const PointerPanel(),
      RemoteMode.keyboard => const KeyboardPanel(),
    };

    // Android's back does the same as the arrow, instead of closing the app.
    return BlocListener<TvTypingCubit, bool>(
      listener: (context, typing) => _followTyping(typing),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave();
        },
        child: BlocListener<RemoteModeCubit, RemoteMode>(
          listener: (context, mode) {
            // Leaving the keyboard page puts the phone's keyboard away at once,
            // not after the page has slid off.
            if (mode != RemoteMode.keyboard) {
              FocusManager.instance.primaryFocus?.unfocus();
            }
            if (!_dragging) unawaited(_slideTo(mode));
          },
          child: UnaScaffold(
            appBar: UnaAppBar(
              // Back to the devices; that ends the connection.
              leading: UnaIconButton.ghost(
                icon: const Icon(PhosphorIconsRegular.arrowLeft),
                semanticLabel: l10n.disconnect,
                onPressed: withTap(context, _leave),
              ),
              title: Text(widget.hostName),
              actions: [
                UnaIconButton.ghost(
                  icon: const Icon(PhosphorIconsRegular.gear),
                  semanticLabel: l10n.settingsTitle,
                  onPressed: withTap(
                    context,
                    () => Navigator.of(context).push(SettingsPage.route()),
                  ),
                ),
              ],
            ),
            body: UnaPageContainer(
              child: UnaColumn(
                gap: GapSize.md,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Only one tab left: no bar needed.
                  if (modes.length > 1)
                    LayoutBuilder(
                      builder: (context, constraints) => Listener(
                        // Only watches the finger; the bar handles the gesture.
                        onPointerDown: (event) =>
                            _dragStart = event.localPosition.dx,
                        onPointerMove: (event) =>
                            _follow(event, constraints.maxWidth),
                        onPointerUp: (_) => _release(),
                        onPointerCancel: (_) => _release(),
                        child: UnaTabBar<RemoteMode>(
                          variant: UnaTabBarVariant.segmented,
                          expandTabs: true,
                          value: mode,
                          onChanged: (mode) {
                            Haptics.selection(context);
                            context.read<RemoteModeCubit>().select(mode);
                          },
                          tabs: [for (final value in modes) tabs[value]!],
                        ),
                      ),
                    ),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (final value in modes)
                          KeyedSubtree(
                            key: ValueKey(value),
                            child: panel(value),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
