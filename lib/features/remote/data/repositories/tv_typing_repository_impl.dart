import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/remote/domain/repositories/tv_typing_repository.dart';

/// Typing reports from the Google TV link, when there is one.
class TvTypingRepositoryImpl implements TvTypingRepository {
  const new({this._link});

  final GoogleTvLink? _link;

  @override
  Stream<bool> typing() => _link?.typing ?? const Stream.empty();
}
