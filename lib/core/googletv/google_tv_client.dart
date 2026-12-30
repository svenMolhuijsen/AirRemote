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

/// An open remote session.
abstract interface class GoogleTvSession {
  /// Presses and releases the Android key with [code].
  void press(int code);

  /// Types [text] into the TV's focused text field, if there is one.
  void type(String text);

  /// Opens [link] in the TV app that handles it.
  void openLink(String link);

  /// Completes when the session ends: true when the TV ended it, false
  /// after [close].
  Future<bool> get ended;

  Future<void> close();
}
