import 'package:equatable/equatable.dart';

/// The few things AirRemote asks of a Google TV, as a seam between the app
/// and the `androidtv_direct` package, so the rest can be tested without a
/// network.
abstract interface class GoogleTvClient {
  /// A new key and certificate for this phone, as PEM.
  Future<String> newIdentity();

  /// Google TVs on the network, each time the list changes.
  Stream<List<GoogleTvService>> browse();

  /// Asks the TV at [host] to show a code.
  Future<GoogleTvPairing> startPairing(
    String host, {
    required String identity,
    required String clientName,
  });

  /// Opens a remote session with a TV paired before.
  Future<GoogleTvSession> connect(
    String host, {
    required String identity,
    required String fingerprint,
  });
}

/// A TV that announces the remote service.
class GoogleTvService extends Equatable {
  const new({required this.name, required this.host});

  final String name;

  /// Its network address.
  final String host;

  @override
  List<Object> get props => [name, host];
}

/// A pairing in progress: the TV shows a code.
abstract interface class GoogleTvPairing {
  /// Sends the code the user typed. Returns the TV's key fingerprint, to
  /// pass to every later [GoogleTvClient.connect].
  Future<String> finish(String code);

  Future<void> cancel();
}

/// Audio going to the TV's voice search.
abstract interface class GoogleTvVoice {
  /// The audio format the TV takes: 16-bit little-endian PCM, mono.
  static const sampleRate = 8000;

  /// Adds recorded [pcm] in that format.
  Future<void> add(List<int> pcm);

  /// Sends the rest; the TV answers on its screen.
  Future<void> close();
}

/// An open remote session.
abstract interface class GoogleTvSession {
  /// Presses and releases the Android key with [code].
  void press(int code);

  /// Types [text] into the TV's focused text field, if there is one.
  void type(String text);

  /// Opens [link] in the TV app that handles it.
  void openLink(String link);

  /// The package of each app that comes to the front on the TV.
  Stream<String> get apps;

  /// True when a text field on the TV takes typing (its keyboard opens),
  /// false when it lets go.
  Stream<bool> get typing;

  /// Opens the TV's voice search and returns the session to feed it
  /// audio. Throws when the TV has no voice search.
  Future<GoogleTvVoice> startVoice();

  /// Completes when the session ends: true when the TV ended it, false
  /// after [close].
  Future<bool> get ended;

  Future<void> close();
}
