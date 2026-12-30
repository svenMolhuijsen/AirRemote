// Glue to the network and the androidtv_direct package; the logic around it
// lives in GoogleTvLink and is tested there with a fake client.
// coverage:ignore-file
import 'dart:async';

import 'package:air_remote/core/googletv/google_tv_client.dart';
import 'package:androidtv_direct/androidtv_direct.dart';
import 'package:flutter/services.dart';

/// [GoogleTvClient] on top of `androidtv_direct`.
class DirectGoogleTvClient implements GoogleTvClient {
  const new({this._network = const MethodChannel('airremote/network')});

  /// The Android side holds a multicast lock while browsing; without it the
  /// Wi-Fi driver drops the mDNS answers.
  final MethodChannel _network;

  @override
  Future<String> newIdentity() async =>
      (await TvClientIdentity.generate(now: DateTime.now())).toPem();

  @override
  Stream<List<GoogleTvService>> browse() {
    final found = <String, GoogleTvService>{};
    StreamSubscription<TvServiceEvent>? events;
    late final StreamController<List<GoogleTvService>> out;
    out = StreamController(
      onListen: () async {
        await _network.invokeMethod<void>('multicastLock', true);
        events = TvMdnsBrowser().browse([TvServiceType.v2]).listen((event) {
          final service = event.service;
          final address = service.addresses.isEmpty
              ? service.host
              : service.addresses.first.address;
          if (address == null) return;
          if (event is TvServiceLost) {
            found.remove(service.instance);
          } else {
            found[service.instance] = GoogleTvService(
              name: service.instance,
              host: address,
            );
          }
          out.add(found.values.toList());
        }, onError: out.addError);
      },
      onCancel: () async {
        await events?.cancel();
        await _network.invokeMethod<void>('multicastLock', false);
      },
    );
    return out.stream;
  }

  @override
  Future<GoogleTvPairing> startPairing(
    String host, {
    required String identity,
    required String clientName,
  }) async => _Pairing(
    await TvPairing.start(
      host,
      identity: TvClientIdentity.fromPem(identity),
      clientName: clientName,
    ),
  );

  @override
  Future<GoogleTvSession> connect(
    String host, {
    required String identity,
    required String fingerprint,
  }) async => _Session(
    await TvRemote.connect(
      host,
      identity: TvClientIdentity.fromPem(identity),
      fingerprint: fingerprint,
      features: {...TvFeature.defaults, TvFeature.ime, TvFeature.voice},
    ),
  );
}

class _Pairing implements GoogleTvPairing {
  new(this._pairing);

  final TvPairing _pairing;

  @override
  Future<String> finish(String code) async =>
      (await _pairing.finish(code)).fingerprint;

  @override
  Future<void> cancel() => _pairing.cancel();
}

class _Session implements GoogleTvSession {
  new(this._remote);

  final TvRemote _remote;

  @override
  void press(int code) => _remote.sendKeyCode(code);

  @override
  void type(String text) => _remote.textField?.insert(text);

  @override
  void openLink(String link) => _remote.openLink(link);

  @override
  Future<GoogleTvVoice> startVoice() async =>
      _Voice(await _remote.startVoice());

  @override
  Stream<bool> get typing =>
      _remote.textFieldChanges.map((field) => field != null).distinct();

  @override
  Stream<String> get apps => _remote.changes
      .map((state) => state.app)
      .where((app) => app != null && app.isNotEmpty)
      .cast<String>()
      .distinct();

  @override
  Future<bool> get ended => _remote.done.then((reason) => reason != null);

  @override
  Future<void> close() => _remote.close();
}

class _Voice implements GoogleTvVoice {
  new(this._voice);

  final TvVoiceSession _voice;

  @override
  Future<void> add(List<int> pcm) => _voice.add(pcm);

  @override
  Future<void> close() => _voice.close();
}
