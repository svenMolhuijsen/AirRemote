import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:air_remote/features/remote/domain/repositories/tv_apps_repository.dart';
import 'package:bloc/bloc.dart';

/// The apps to offer on the TV: the known ones, then the ones the user
/// opened on the TV before, the last opened first.
class TvAppsCubit extends Cubit<List<TvApp>> {
  new({required this._repository}) : super(TvApp.known);

  final TvAppsRepository _repository;
  StreamSubscription<String>? _foreground;
  List<String> _seen = const [];

  /// How many learned apps are kept.
  static const maxSeen = 20;

  /// The launcher, settings and services of the TV: not apps to open.
  static const system = [
    'com.google.android.tvlauncher',
    'com.google.android.apps.tv.launcherx',
    'com.google.android.tv.remote.service',
    'com.google.android.katniss',
    'com.android.tv.settings',
    'com.android.systemui',
  ];

  /// Reads the apps seen before and starts listening for new ones.
  Future<void> load() async {
    _seen = await _repository.load();
    _emit();
    await _foreground?.cancel();
    _foreground = _repository.foreground().listen(_saw);
  }

  void _saw(String package) {
    if (system.any(package.startsWith)) return;
    _seen = [
      package,
      ..._seen.where((seen) => seen != package),
    ].take(maxSeen).toList();
    _emit();
    unawaited(_repository.save(_seen));
  }

  void _emit() {
    final known = {for (final app in TvApp.known) app.package};
    emit([
      ...TvApp.known,
      for (final package in _seen)
        if (!known.contains(package) && !system.any(package.startsWith))
          TvApp.fromPackage(package),
    ]);
  }

  @override
  Future<void> close() async {
    await _foreground?.cancel();
    await super.close();
  }
}
