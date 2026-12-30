/// The range of the mouse speed, for the trackpad and the air mouse.
abstract final class PointerSensitivity {
  /// The slowest.
  static const min = 0.1;

  /// The fastest: six times the default.
  static const max = 3.0;

  /// Where a new install starts.
  static const standard = 0.5;

  /// [value] within [min] and [max].
  static double clamp(double value) => value.clamp(min, max);
}
