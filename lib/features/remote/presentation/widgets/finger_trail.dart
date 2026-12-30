import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Leaves a glowing trail behind each finger that moves over [child]; the
/// trail thins and fades out within [lifetime].
///
/// It only draws: the touches still reach [child] as before. With reduced
/// motion there is no trail.
class FingerTrail extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  /// How long a point of the trail stays visible.
  static const lifetime = Duration(milliseconds: 420);

  /// The width of the trail right under the finger.
  static const width = 6.0;

  @override
  State<FingerTrail> createState() => FingerTrailState();
}

@visibleForTesting
class FingerTrailState extends State<FingerTrail>
    with SingleTickerProviderStateMixin {
  final _trail = _Trail();
  late final Ticker _ticker = createTicker(_onTick);

  /// The points still visible, over all fingers.
  @visibleForTesting
  int get pointCount => _trail.pointCount;

  @override
  void dispose() {
    _ticker.dispose();
    _trail.dispose();
    super.dispose();
  }

  /// Time since the ticker started, from its frames: the fade follows
  /// what is on screen. It starts at zero again with every new trail.
  Duration _elapsed = Duration.zero;

  Duration _time() => _elapsed;

  void _add(PointerEvent event) {
    if (Motion.of(context).reduced) return;
    if (!_ticker.isActive) {
      _elapsed = Duration.zero;
      // Runs until the trail has faded; nothing waits for it.
      _ticker.start();
    }
    _trail.add(event.pointer, event.localPosition, _elapsed);
  }

  void _onTick(Duration elapsed) {
    _elapsed = elapsed;
    _trail.prune(elapsed - FingerTrail.lifetime);
    if (_trail.pointCount == 0) _ticker.stop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _add,
      onPointerMove: _add,
      onPointerUp: (event) => _trail.lift(event.pointer),
      onPointerCancel: (event) => _trail.lift(event.pointer),
      child: ClipRRect(
        borderRadius: theme.radius,
        child: CustomPaint(
          foregroundPainter: _TrailPainter(
            trail: _trail,
            clock: _time,
            color: theme.colorScheme.primary,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _Point {
  const new(this.position, this.time);

  final Offset position;
  final Duration time;
}

/// The recent points of every finger, oldest first. Notifies on every
/// change, so the painter repaints.
class _Trail extends ChangeNotifier {
  final Map<int, List<_Point>> _strokes = {};

  /// Strokes of fingers already lifted, still fading out.
  final List<List<_Point>> _lifted = [];

  int get pointCount =>
      _strokes.values.fold(0, (sum, s) => sum + s.length) +
      _lifted.fold(0, (sum, s) => sum + s.length);

  Iterable<List<_Point>> get strokes => _strokes.values.followedBy(_lifted);

  void add(int pointer, Offset position, Duration time) {
    (_strokes[pointer] ??= []).add(_Point(position, time));
    notifyListeners();
  }

  void lift(int pointer) {
    final stroke = _strokes.remove(pointer);
    if (stroke != null) _lifted.add(stroke);
  }

  /// Drops the points from before [oldest].
  void prune(Duration oldest) {
    for (final stroke in strokes) {
      stroke.removeWhere((p) => p.time < oldest);
    }
    _lifted.removeWhere((s) => s.isEmpty);
    notifyListeners();
  }
}

class _TrailPainter extends CustomPainter {
  new({required this.trail, required this.clock, required this.color})
    : super(repaint: trail);

  final _Trail trail;
  final Duration Function() clock;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final now = clock();
    final life = FingerTrail.lifetime.inMicroseconds;
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final core = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final stroke in trail.strokes) {
      for (var i = 1; i < stroke.length; i++) {
        final age = (now - stroke[i].time).inMicroseconds / life;
        // Fresh points are bright and wide; old ones thin and fade.
        final left = (1 - age).clamp(0.0, 1.0);
        if (left == 0) continue;
        final from = stroke[i - 1].position;
        final to = stroke[i].position;
        glow
          ..color = color.withValues(alpha: .35 * left)
          ..strokeWidth = FingerTrail.width * 2.4 * left;
        core
          ..color = color.withValues(alpha: .9 * left)
          ..strokeWidth = FingerTrail.width * left;
        canvas
          ..drawLine(from, to, glow)
          ..drawLine(from, to, core);
      }
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.color != color;
}
