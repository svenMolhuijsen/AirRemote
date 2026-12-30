import 'dart:async';

import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/keyboard_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/remote_control_panel.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The connected remote: the three modes side by side on one strip, and the
/// mode bar above them.
///
/// The strip moves with the bar's pill. A tap slides it on the same spring
/// as the pill; a finger dragged along the bar takes it along live, and on
/// release it springs to the chosen mode. The strip itself does not swipe,
/// so drags on the mouse surface stay drags.
class RemotePage extends StatefulWidget {
  const new({required this.hostName, super.key});

  final String hostName;

  @override
  State<RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends State<RemotePage> {
  late final PageController _pages = PageController(
    initialPage: context.read<RemoteModeCubit>().state.index,
  );

  /// Where a finger went down on the bar, while it is there.
  double? _dragStart;
  bool _dragging = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _slideTo(RemoteMode mode) async {
    if (!_pages.hasClients) return;
    final spring = UnaTheme.of(context).motion.snappy;
    if (spring.isInstant) {
      _pages.jumpToPage(mode.index);
      return;
    }
    await _pages.animateToPage(
      mode.index,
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
    final tabs = RemoteMode.values.length;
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mode = context.watch<RemoteModeCubit>().state;

    return BlocListener<RemoteModeCubit, RemoteMode>(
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
          title: Text(widget.hostName),
          automaticallyImplyLeading: false,
          actions: [
            UnaIconButton.ghost(
              icon: const Icon(PhosphorIconsRegular.power),
              semanticLabel: l10n.disconnect,
              onPressed: () => context.read<ConnectionBloc>().add(
                const DisconnectionRequested(),
              ),
            ),
          ],
        ),
        body: UnaPageContainer(
          child: UnaColumn(
            gap: GapSize.md,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => Listener(
                  // Only watches the finger; the bar handles the gesture.
                  onPointerDown: (event) => _dragStart = event.localPosition.dx,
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
                    tabs: [
                      UnaTab(
                        value: RemoteMode.gamepad,
                        semanticLabel: l10n.modeGamepad,
                        tooltip: l10n.modeGamepad,
                        child: const PhosphorIcon(
                          PhosphorIconsRegular.gameController,
                        ),
                      ),
                      UnaTab(
                        value: RemoteMode.remote,
                        semanticLabel: l10n.modeRemote,
                        tooltip: l10n.modeRemote,
                        child: const PhosphorIcon(
                          PhosphorIconsRegular.television,
                        ),
                      ),
                      UnaTab(
                        value: RemoteMode.pointer,
                        semanticLabel: l10n.modePointer,
                        tooltip: l10n.modePointer,
                        child: const PhosphorIcon(PhosphorIconsRegular.cursor),
                      ),
                      UnaTab(
                        value: RemoteMode.keyboard,
                        semanticLabel: l10n.modeKeyboard,
                        tooltip: l10n.modeKeyboard,
                        child: const PhosphorIcon(
                          PhosphorIconsRegular.keyboard,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    GamepadPanel(),
                    RemoteControlPanel(),
                    PointerPanel(),
                    KeyboardPanel(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
