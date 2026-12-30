import 'dart:async';

import 'package:air_remote/core/googletv/google_tv_client.dart';
import 'package:air_remote/core/googletv/google_tv_store.dart';

/// The phone's one connection to a Google TV over Wi-Fi, shared by the
/// pairing side, which opens it, and the input side, which sends keys on
/// it.
class GoogleTvLink {
  new({
    required this._client,
    required this._store,
    this.clientName = 'AirRemote',
  });

  final GoogleTvClient _client;
  final GoogleTvStore _store;

  /// The name the TV shows while pairing.
  final String clientName;

  GoogleTvPairing? _pairing;
  String? _pairingHost;
  GoogleTvSession? _session;
  final _dropped = StreamController<String>.broadcast();
  final _apps = StreamController<String>.broadcast();
  StreamSubscription<String>? _appReports;
  final _typing = StreamController<bool>.broadcast();
  StreamSubscription<bool>? _typingReports;

  /// TVs on the network, each time the list changes.
  Stream<List<GoogleTvService>> browse() => _client.browse();

  /// Addresses of TVs that ended a working session themselves.
  Stream<String> get dropped => _dropped.stream;

  /// The package of each app that comes to the front on the connected TV.
  Stream<String> get foregroundApps => _apps.stream;

  /// True when the connected TV opens its keyboard, false when it closes.
  Stream<bool> get typing => _typing.stream;

  /// Whether a session is open, so keys reach a TV.
  bool get isConnected => _session != null;

  Future<String> _identity() async {
    final stored = await _store.identity();
    if (stored != null) return stored;
    final fresh = await _client.newIdentity();
    await _store.saveIdentity(fresh);
    return fresh;
  }

  /// Connects to the TV at [host]. Returns true when it is open at once (the
  /// TV knew the phone), false when the TV now shows a code for [finish].
  Future<bool> open(String host) async {
    await close();
    final identity = await _identity();
    final fingerprint = await _store.fingerprint(host);
    if (fingerprint != null) {
      try {
        _attach(
          host,
          await _client.connect(
            host,
            identity: identity,
            fingerprint: fingerprint,
          ),
        );
        return true;
      } on Object {
        // The TV forgot the phone, or changed its key: pair again.
      }
    }
    _pairing = await _client.startPairing(
      host,
      identity: identity,
      clientName: clientName,
    );
    _pairingHost = host;
    return false;
  }

  /// Sends the [code] the TV shows, remembers the TV and opens the session.
  /// Does nothing when [open] connected at once.
  Future<void> finish(String code) async {
    final pairing = _pairing;
    final host = _pairingHost;
    if (pairing == null || host == null) return;
    final fingerprint = await pairing.finish(code);
    _pairing = null;
    _pairingHost = null;
    await _store.saveFingerprint(host, fingerprint);
    _attach(
      host,
      await _client.connect(
        host,
        identity: await _identity(),
        fingerprint: fingerprint,
      ),
    );
  }

  void _attach(String host, GoogleTvSession session) {
    _session = session;
    unawaited(_appReports?.cancel());
    _appReports = session.apps.listen(_apps.add);
    unawaited(_typingReports?.cancel());
    _typingReports = session.typing.listen(_typing.add);
    unawaited(
      session.ended.then((byTv) {
        if (!identical(_session, session)) return;
        _session = null;
        if (byTv) _dropped.add(host);
      }),
    );
  }

  /// Presses the Android key with [code] on the open session.
  void press(int code) => _session?.press(code);

  /// Types [text] into the TV's focused field on the open session.
  void type(String text) => _session?.type(text);

  /// Opens the voice search of the connected TV; null without a session.
  Future<GoogleTvVoice?> startVoice() async => await _session?.startVoice();

  /// Opens [link] on the TV of the open session.
  void openLink(String link) => _session?.openLink(link);

  /// Ends a pairing or a session.
  Future<void> close() async {
    final pairing = _pairing;
    final session = _session;
    _pairing = null;
    _pairingHost = null;
    _session = null;
    await pairing?.cancel();
    await session?.close();
  }
}
