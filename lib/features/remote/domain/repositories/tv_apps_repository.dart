/// The apps seen in front on the TV, kept so the apps list grows with use.
abstract interface class TvAppsRepository {
  /// Packages seen before, the last seen first.
  Future<List<String>> load();

  Future<void> save(List<String> packages);

  /// The package of each app that comes to the front on the TV.
  Stream<String> foreground();
}
