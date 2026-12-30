import 'dart:async';

import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/remote/data/repositories/tv_typing_repository_impl.dart';
import 'package:air_remote/features/remote/domain/repositories/tv_typing_repository.dart';
import 'package:air_remote/features/remote/domain/usecases/watch_tv_typing.dart';
import 'package:air_remote/features/remote/presentation/cubit/tv_typing_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLink extends Mock implements GoogleTvLink;

class _MockRepository extends Mock implements TvTypingRepository;

void main() {
  test('typing reports come from the link, none without one', () {
    final link = _MockLink();
    when(() => link.typing).thenAnswer((_) => Stream.value(true));
    expect(TvTypingRepositoryImpl(link: link).typing(), emits(true));
    expect(const TvTypingRepositoryImpl().typing(), emitsDone);
  });

  late _MockRepository repository;

  setUp(() {
    repository = _MockRepository();
    when(() => repository.typing())
        .thenAnswer((_) => Stream.fromIterable([true, false]));
  });

  blocTest<TvTypingCubit, bool>(
    'follows the TV keyboard',
    build: () => TvTypingCubit(watchTvTyping: WatchTvTyping(repository)),
    expect: () => [true, false],
  );
}
