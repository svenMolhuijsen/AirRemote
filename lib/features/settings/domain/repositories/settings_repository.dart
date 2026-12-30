import 'package:air_remote/features/settings/domain/entities/app_settings.dart';

abstract interface class SettingsRepository {
  /// The saved settings, or the defaults when nothing was saved yet.
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}
