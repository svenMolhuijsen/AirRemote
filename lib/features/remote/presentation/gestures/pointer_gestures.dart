import 'dart:async';
import 'dart:ui';

import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:flutter/gestures.dart';

/// Turns raw finger events on the touch surface into mouse actions.
///
/// One finger moves the pointer. A touch is a click only when the finger
/// did not move and is lifted. A still finger that rests for [holdDelay]
/// starts a selection, which ends when the finger is lifted. Two or more
/// fingers scroll.
///
/// Holds no widget state, so it can be tested without a widget tree.
class PointerGestures {
  new({
    required this.onDrag,
    required this.onScroll,
    required this.onClick,
    required this.onSelectionStart,
    required this.onSelectionEnd,
    required this.onScrollDetent,
  });

  /// Finger travel, in logical pixels, that still counts as a tap. Movement
  /// inside it is held back, so a click lands where the pointer was.
  static const clickSlop = 8.0;

  /// How long a still finger rests before a selection starts.
  static const Duration holdDelay = kLongPressTimeout;

  /// The pointer moved by this many pixels.
  final void Function(Offset delta) onDrag;

  /// The page scrolled by this many pixels.
  final void Function(Offset delta) onScroll;

  /// A still tap was released.
  final VoidCallback onClick;

  /// A still finger rested long enough to start selecting.
  final VoidCallback onSelectionStart;

  /// The selecting finger was lifted.
  final VoidCallback onSelectionEnd;

  /// The scroll passed another [HapticPatterns.scrollDetent].
  final VoidCallback onScrollDetent;

  final Map<int, Offset> _fingers = {};
  Offset _heldBack = Offset.zero;
  double _travel = 0;
  double _scrollTravel = 0;
  bool _moved = false;
  bool _multiTouch = false;
  bool _selecting = false;
  Timer? _hold;

  /// Whether a selection is in progress.
  bool get selecting => _selecting;

  /// A finger touched the surface.
  void down(int pointer, Offset position) {
    _fingers[pointer] = position;
    if (_fingers.length == 1) {
      _travel = 0;
      _scrollTravel = 0;
      _heldBack = Offset.zero;
      _moved = false;
      _multiTouch = false;
      _hold = Timer(holdDelay, _beginSelection);
    } else {
      _multiTouch = true;
      _hold?.cancel();
    }
  }

  /// A finger moved to [position].
  void move(int pointer, Offset position) {
    final last = _fingers[pointer];
    if (last == null) return;
    final delta = position - last;
    _fingers[pointer] = position;

    if (_multiTouch) {
      // Each finger reports its own move; share the scroll between them.
      _scroll(delta / _fingers.length.toDouble());
      return;
    }

    _travel += delta.distance;
    if (_moved) {
      onDrag(delta);
      return;
    }
    _heldBack += delta;
    if (_travel > clickSlop) {
      _moved = true;
      _hold?.cancel();
      onDrag(_heldBack);
      _heldBack = Offset.zero;
    }
  }

  /// A finger was lifted.
  void up(int pointer) {
    _fingers.remove(pointer);
    if (_fingers.isNotEmpty) return;
    _hold?.cancel();
    if (_selecting) {
      _endSelection();
    } else if (!_moved && !_multiTouch) {
      onClick();
    }
  }

  /// The system took a finger away, for example for a system gesture.
  void cancel(int pointer) {
    _fingers.remove(pointer);
    if (_fingers.isNotEmpty) return;
    _hold?.cancel();
    if (_selecting) _endSelection();
  }

  /// Stops the hold timer; call when the surface goes away.
  void dispose() => _hold?.cancel();

  void _beginSelection() {
    _selecting = true;
    onSelectionStart();
  }

  void _endSelection() {
    _selecting = false;
    onSelectionEnd();
  }

  void _scroll(Offset delta) {
    onScroll(delta);
    _scrollTravel += delta.distance;
    if (_scrollTravel >= HapticPatterns.scrollDetent) {
      _scrollTravel %= HapticPatterns.scrollDetent;
      onScrollDetent();
    }
  }
}
