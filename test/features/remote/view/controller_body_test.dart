import 'dart:ui';

import 'package:air_remote/features/remote/presentation/widgets/controller_body.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const size = Size(780, 420);

  test('the outline is mirrored and has two grips', () {
    final outline = controllerOutline(size);
    final bounds = outline.getBounds();
    // Symmetric round the middle.
    expect(
      bounds.left,
      moreOrLessEquals(size.width - bounds.right, epsilon: .01),
    );
    // The grips reach the bottom; between them the body is cut away.
    expect(outline.contains(const Offset(.15 * 780, .95 * 420)), isTrue);
    expect(outline.contains(const Offset(.85 * 780, .95 * 420)), isTrue);
    expect(outline.contains(const Offset(.5 * 780, .9 * 420)), isFalse);
    // The top dips a little in the middle.
    expect(outline.contains(const Offset(.5 * 780, .05 * 420)), isFalse);
    expect(outline.contains(const Offset(.5 * 780, .2 * 420)), isTrue);
  });

  test('repaints only when a colour changes', () {
    const a = ControllerBodyPainter(
      fill: Color(0xff000000),
      border: Color(0xff111111),
      shadow: Color(0xff222222),
    );
    const same = ControllerBodyPainter(
      fill: Color(0xff000000),
      border: Color(0xff111111),
      shadow: Color(0xff222222),
    );
    const other = ControllerBodyPainter(
      fill: Color(0xff333333),
      border: Color(0xff111111),
      shadow: Color(0xff222222),
    );
    expect(a.shouldRepaint(same), isFalse);
    expect(a.shouldRepaint(other), isTrue);
  });
}
