import 'dart:async';

import 'package:air_remote/features/remote/domain/repositories/tv_typing_repository.dart';
import 'package:bloc/bloc.dart';

/// Whether the TV's keyboard is open, so the remote can show its own.
class TvTypingCubit extends Cubit<bool> {
  new({required TvTypingRepository repository}) : super(false) {
    _reports = repository.typing().listen(emit);
  }

  late final StreamSubscription<bool> _reports;

  @override
  Future<void> close() async {
    await _reports.cancel();
    await super.close();
  }
}
