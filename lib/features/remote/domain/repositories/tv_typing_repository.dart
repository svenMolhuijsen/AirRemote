/// Whether the TV wants typing: a text field on it took the focus.
abstract interface class TvTypingRepository {
  /// True when the TV's keyboard opens, false when it closes.
  Stream<bool> typing();
}
