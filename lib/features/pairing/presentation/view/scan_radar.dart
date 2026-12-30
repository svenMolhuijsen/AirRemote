import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Shows that the phone is looking: rings grow out of a dot and fade, one
/// after another, for as long as it is on screen.
///
/// With reduced motion turned on the rings stand still.
class ScanRadar extends StatefulWidget {
  const new({required this.label, this.centre, super.key});

  /// Text below the rings, for example "Searching…".
  final String label;

  /// Drawn in the middle instead of the dot, for example a device icon.
  final Widget? centre;

  /// How long one ring takes to grow from the dot to the edge.
  static const period = Duration(milliseconds: 2400);

  /// How many rings are on their way at the same time.
  static const rings = 3;

  @override
  State<ScanRadar> createState() => _ScanRadarState();
}

class _ScanRadarState extends State<ScanRadar>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: ScanRadar.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      // A loop that never ends; its ticker future needs no await.
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Semantics(
      liveRegion: true,
      label: widget.label,
      excludeSemantics: true,
      child: UnaColumn(
        gap: GapSize.sm,
        children: [
          SizedBox.square(
            dimension: 132,
            child: CustomPaint(
              painter: _RadarPainter(
                progress: _controller,
                color: theme.colorScheme.primary,
                core: widget.centre == null ? _RadarPainter.dot : 26,
              ),
              child: widget.centre == null
                  ? null
                  : Center(
                      child: IconTheme.merge(
                        data: IconThemeData(
                          color: theme.colorScheme.primaryForeground,
                          size: 24,
                        ),
                        child: widget.centre!,
                      ),
                    ),
            ),
          ),
          Text(widget.label, style: theme.textTheme.muted),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  new({required this.progress, required this.color, required this.core})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  /// The radius of the filled middle the rings grow out of.
  final double core;

  static const dot = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final reach = size.shortestSide / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < ScanRadar.rings; i++) {
      final t = (progress.value + i / ScanRadar.rings) % 1;
      // Eases out, so a ring leaves the dot quickly and slows at the edge.
      final grown = Curves.easeOut.transform(t);
      ring.color = color.withValues(alpha: (1 - t) * 0.6);
      canvas.drawCircle(centre, core + (reach - core) * grown, ring);
    }
    canvas.drawCircle(centre, core, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.color != color || old.core != core;
}
