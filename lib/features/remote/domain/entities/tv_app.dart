/// Streaming apps a Google TV opens from a link.
///
/// The TV's remote protocol cannot list the apps a TV has, so these are the
/// common ones. A link that no app on the TV handles does nothing.
enum TvApp {
  youtube('https://www.youtube.com'),
  netflix('https://www.netflix.com/title'),
  primeVideo('https://app.primevideo.com'),
  disneyPlus('https://www.disneyplus.com'),
  spotify('spotify://');

  new(this.link);

  /// The link the TV opens the app with.
  final String link;
}
