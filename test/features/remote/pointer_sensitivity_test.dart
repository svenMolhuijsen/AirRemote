import 'package:air_remote/features/remote/domain/entities/pointer_sensitivity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('clamps to the range and starts in it', () {
    expect(PointerSensitivity.clamp(0), PointerSensitivity.min);
    expect(PointerSensitivity.clamp(9), PointerSensitivity.max);
    expect(PointerSensitivity.clamp(1), 1);
    expect(
      PointerSensitivity.standard,
      inInclusiveRange(PointerSensitivity.min, PointerSensitivity.max),
    );
  });
}
