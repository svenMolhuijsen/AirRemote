import 'package:equatable/equatable.dart';

/// An app a Google TV can open: its name, its Android package and the deep
/// link the TV opens it with.
///
/// The TV's remote protocol cannot list the apps a TV has, nor open one by
/// its package, so only the apps in [known] are offered.
class TvApp extends Equatable {
  const new({required this.name, required this.package, required this.link});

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

  /// The apps offered: each opens through its deep link.
  static const List<TvApp> known = [
    youtube,
    netflix,
    primeVideo,
    disneyPlus,
    spotify,
  ];

  final String name;
  final String package;
  final String link;

  @override
  List<Object> get props => [name, package, link];
}
