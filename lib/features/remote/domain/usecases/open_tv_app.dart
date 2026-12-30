import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';

class OpenTvApp {
  const new(this._repository);

  final RemoteInputRepository _repository;

  Future<void> call(TvApp app) => _repository.openApp(app);
}
