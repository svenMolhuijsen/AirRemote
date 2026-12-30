import 'package:air_remote/features/remote/domain/repositories/tv_typing_repository.dart';

/// Whether the TV wants typing: true when its keyboard opens, false when it
/// closes.
class WatchTvTyping {
  const new(this._repository);

  final TvTypingRepository _repository;

  Stream<bool> call() => _repository.typing();
}
