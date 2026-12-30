import 'package:equatable/equatable.dart';

/// An app a Google TV can open: its name, its Android package and the link
/// the TV opens it with.
///
/// The TV's remote protocol cannot list the apps a TV has. It does say which
/// app is in front, so the phone learns the apps the user opens. For a
/// known app the link is its deep link; for any other it is its Play Store
/// page, from where the TV opens it.
class TvApp extends Equatable {
  const new({required this.name, required this.package, required this.link});

  /// The app for [package]: a known one, or one opened through the store.
  factory fromPackage(String package) {
    for (final app in known) {
      if (app.package == package) return app;
    }
    return TvApp(
      name: nameOf(package),
      package: package,
      link: 'market://details?id=$package',
    );
  }

  static const youtube = TvApp(
    name: 'YouTube',
    package: 'com.google.android.youtube.tv',
    link: 'https://www.youtube.com',
  );
  static const netflix = TvApp(
    name: 'Netflix',
    package: 'com.netflix.ninja',
    link: 'https://www.netflix.com/title',
  );
  static const primeVideo = TvApp(
    name: 'Prime Video',
    package: 'com.amazon.amazonvideo.livingroom',
    link: 'https://app.primevideo.com',
  );
  static const disneyPlus = TvApp(
    name: 'Disney+',
    package: 'com.disney.disneyplus',
    link: 'https://www.disneyplus.com',
  );
  static const spotify = TvApp(
    name: 'Spotify',
    package: 'com.spotify.tv.android',
    link: 'spotify://',
  );

  /// Apps with a deep link, always offered.
  static const List<TvApp> known = [
    youtube,
    netflix,
    primeVideo,
    disneyPlus,
    spotify,
  ];

  /// A readable name from a package: `nl.uitzendinggemist` → Uitzendinggemist,
  /// skipping the trailing `tv`, `android` or `app` parts many packages have.
  static String nameOf(String package) {
    const filler = {'tv', 'android', 'app', 'atv', 'androidtv', 'leanback'};
    final parts = package.split('.').reversed;
    final word = parts.firstWhere(
      (part) => part.isNotEmpty && !filler.contains(part.toLowerCase()),
      orElse: () => package,
    );
    return word[0].toUpperCase() + word.substring(1);
  }

  final String name;
  final String package;
  final String link;

  /// Whether the app opens through its store page rather than directly.
  bool get viaStore => link.startsWith('market://');

  @override
  List<Object> get props => [name, package, link];
}
