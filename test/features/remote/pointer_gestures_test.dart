import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/features/remote/presentation/gestures/pointer_gestures.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> events;
  late List<Offset> drags;
  late List<Offset> scrolls;
  late PointerGestures gestures;

  setUp(() {
    events = [];
    drags = [];
    scrolls = [];
    gestures = PointerGestures(
      onDrag: drags.add,
      onScroll: scrolls.add,
      onClick: () => events.add('click'),
      onSelectionStart: () => events.add('start'),
      onSelectionEnd: () => events.add('end'),
      onScrollDetent: () => events.add('detent'),
    );
  });

  tearDown(() => gestures.dispose());

  test('a still tap clicks on release', () {
    gestures
      ..down(1, Offset.zero)
      ..up(1);
    expect(events, ['click']);
    expect(drags, isEmpty);
  });

  test('movement inside the slop is held back and still clicks', () {
    gestures
      ..down(1, Offset.zero)
      ..move(1, const Offset(3, 0))
      ..up(1);
    expect(events, ['click']);
    expect(drags, isEmpty);
  });

  test('leaving the slop sends the held-back movement, then drags', () {
    gestures
      ..down(1, Offset.zero)
      ..move(1, const Offset(5, 0))
      ..move(1, const Offset(10, 0))
      ..move(1, const Offset(12, 1))
      ..up(1);
    expect(drags, [const Offset(10, 0), const Offset(2, 1)]);
    expect(events, isEmpty);
  });

  test('moves of an unknown finger are ignored', () {
    gestures.move(9, const Offset(50, 50));
    expect(drags, isEmpty);
  });

  test('a still hold selects until the finger is lifted', () {
    fakeAsync((async) {
      gestures.down(1, Offset.zero);
      async.elapse(PointerGestures.holdDelay);
      expect(gestures.selecting, isTrue);
      gestures.up(1);
      expect(gestures.selecting, isFalse);
      expect(events, ['start', 'end']);
    });
  });

  test('moving before the hold delay cancels the selection', () {
    fakeAsync((async) {
      gestures
        ..down(1, Offset.zero)
        ..move(1, const Offset(20, 0));
      async.elapse(PointerGestures.holdDelay);
      gestures.up(1);
      expect(events, isEmpty);
    });
  });

  test('a cancelled finger ends the selection', () {
    fakeAsync((async) {
      gestures.down(1, Offset.zero);
      async.elapse(PointerGestures.holdDelay);
      gestures.cancel(1);
      expect(events, ['start', 'end']);
    });
  });

  test('a cancelled finger without selection does nothing', () {
    gestures
      ..down(1, Offset.zero)
      ..down(2, Offset.zero)
      ..cancel(2)
      ..cancel(1);
    expect(events, isEmpty);
  });

  test('two fingers scroll, shared between them, with detents', () {
    fakeAsync((async) {
      gestures
        ..down(1, Offset.zero)
        ..down(2, const Offset(40, 0))
        ..move(1, const Offset(0, 60));
      async.elapse(PointerGestures.holdDelay);
      gestures
        ..up(2)
        ..up(1);
      expect(scrolls, [const Offset(0, 30)]);
      expect(30, greaterThan(HapticPatterns.scrollDetent));
      expect(events, ['detent']);
    });
  });
}
