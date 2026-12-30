import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the phone keeps what Google TVs trust it by: its own key and
/// certificate, and the fingerprint of each TV it paired with.
///
/// The key can control every paired TV, so it lives in the platform's
/// protected storage (the Android Keystore), not in plain preferences.
abstract interface class GoogleTvStore {
  Future<String?> identity();

  Future<void> saveIdentity(String pem);

  /// The fingerprint of the TV at [host], when it was paired.
  Future<String?> fingerprint(String host);

  Future<void> saveFingerprint(String host, String fingerprint);
}

/// [GoogleTvStore] in [FlutterSecureStorage].
class SecureGoogleTvStore implements GoogleTvStore {
  new({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _identity = 'googletv.identity';
  static const _fingerprints = 'googletv.fingerprints';

  @override
  Future<String?> identity() => _storage.read(key: _identity);

  @override
  Future<void> saveIdentity(String pem) =>
      _storage.write(key: _identity, value: pem);

  Future<Map<String, Object?>> _all() async {
    final raw = await _storage.read(key: _fingerprints);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, Object?>;
    } on FormatException {
      return {};
    }
  }

  @override
  Future<String?> fingerprint(String host) async {
    final value = (await _all())[host];
    return value is String ? value : null;
  }

  @override
  Future<void> saveFingerprint(String host, String fingerprint) async {
    final all = await _all()
      ..[host] = fingerprint;
    await _storage.write(key: _fingerprints, value: jsonEncode(all));
  }
}
