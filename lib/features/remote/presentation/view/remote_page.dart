import 'dart:async';

import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/keyboard_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_panel.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The connected remote: the three modes side by side on one strip, and
/// una's floating mode bar at the bottom.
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
  /// The floating bar's margin on each side.
  static const sideMargin = 16.0;

  late final PageController _pages = PageController(
    initialPage: context.read<RemoteModeCubit>().state.index,
  );

  /// Where a finger went down on the bar, and the strip's page then.
  double? _dragStart;
  double _startPage = 0;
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

  /// Follows a finger on the bar: one tab's width of travel is one page.
  /// The floating bar centres its own pill, so the tab width is taken from
  /// the bar's width less its side margins.
  void _follow(PointerMoveEvent event, double barWidth) {
    final start = _dragStart;
    if (start == null || !_pages.hasClients) return;
    final dx = event.localPosition.dx - start;
    if (!_dragging && dx.abs() < kTouchSlop) return;
    _dragging = true;
    final tabs = RemoteMode.values.length;
    final tabWidth = (barWidth - 2 * sideMargin) / tabs;
    final page = (_startPage + dx / tabWidth).clamp(0.0, tabs - 1.0);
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
        // Una's floating bar: with Liquid Glass a lens slides between the
        // modes, as on iOS 26.
        bottomNavigationBar: LayoutBuilder(
          builder: (context, constraints) => Listener(
            // Only watches the finger; the bar handles the gesture.
            onPointerDown: (event) {
              _dragStart = event.localPosition.dx;
              _startPage = _pages.page ?? mode.index.toDouble();
            },
            onPointerMove: (event) => _follow(event, constraints.maxWidth),
            onPointerUp: (_) => _release(),
            onPointerCancel: (_) => _release(),
            child: UnaBottomNavigationBar(
              floating: true,
              showLabels: true,
              selectedIndex: mode.index,
              onDestinationSelected: (index) {
                Haptics.selection(context);
                context.read<RemoteModeCubit>().select(
                  RemoteMode.values[index],
                );
              },
              destinations: [
                UnaNavigationDestination(
                  icon: const PhosphorIcon(PhosphorIconsRegular.cursor),
                  selectedIcon: const PhosphorIcon(PhosphorIconsFill.cursor),
                  label: l10n.modePointer,
                ),
                UnaNavigationDestination(
                  icon: const PhosphorIcon(PhosphorIconsRegular.gameController),
                  selectedIcon: const PhosphorIcon(
                    PhosphorIconsFill.gameController,
                  ),
                  label: l10n.modeGamepad,
                ),
                UnaNavigationDestination(
                  icon: const PhosphorIcon(PhosphorIconsRegular.keyboard),
                  selectedIcon: const PhosphorIcon(PhosphorIconsFill.keyboard),
                  label: l10n.modeKeyboard,
                ),
              ],
            ),
          ),
        ),
        body: UnaPageContainer(
          child: UnaColumn(
            gap: GapSize.md,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    PointerPanel(),
                    GamepadPanel(),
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
