import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/remote/domain/repositories/tv_apps_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the seen apps in the platform's key-value store and hears new ones
/// from the Google TV link, when there is one.
class TvAppsRepositoryImpl implements TvAppsRepository {
  new({this._link, Future<SharedPreferences>? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance();

  final GoogleTvLink? _link;
  final Future<SharedPreferences> _preferences;

  static const _key = 'tv.apps.seen';

  @override
  Future<List<String>> load() async =>
      (await _preferences).getStringList(_key) ?? const [];

  @override
  Future<void> save(List<String> packages) async {
    await (await _preferences).setStringList(_key, packages);
  }

  @override
  Stream<String> foreground() => _link?.foregroundApps ?? const Stream.empty();
}
