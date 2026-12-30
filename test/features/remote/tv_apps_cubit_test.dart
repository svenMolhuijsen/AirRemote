import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:air_remote/features/remote/domain/repositories/tv_apps_repository.dart';
import 'package:air_remote/features/remote/presentation/cubit/tv_apps_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements TvAppsRepository;

void main() {
  late _MockRepository repository;
  late StreamController<String> foreground;

  setUp(() {
    repository = _MockRepository();
    foreground = StreamController<String>();
    when(() => repository.load())
        .thenAnswer((_) async => ['com.plexapp.android']);
    when(() => repository.save(any())).thenAnswer((_) async {});
    when(() => repository.foreground()).thenAnswer((_) => foreground.stream);
  });

  tearDown(() => unawaited(foreground.close()));

  test('known apps first, then the ones seen, the last seen first', () async {
    final cubit = TvAppsCubit(repository: repository);
    expect(cubit.state, TvApp.known);
    await cubit.load();
    expect(cubit.state.last.package, 'com.plexapp.android');

    foreground
      ..add('nl.uitzendinggemist.tv')
      ..add('com.google.android.tvlauncher')
      ..add('com.android.tv.settings')
      ..add('com.google.android.tv.remote.service')
      ..add('com.netflix.ninja');
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.skip(TvApp.known.length).map((a) => a.package), [
      'nl.uitzendinggemist.tv',
      'com.plexapp.android',
    ]);
    verify(
      () => repository.save([
        'com.netflix.ninja',
        'nl.uitzendinggemist.tv',
        'com.plexapp.android',
      ]),
    ).called(1);
    await cubit.close();
  });

  test('keeps at most twenty learned apps', () async {
    final cubit = TvAppsCubit(repository: repository);
    await cubit.load();
    for (var i = 0; i < 30; i++) {
      foreground.add('app.number$i');
    }
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.length, TvApp.known.length + TvAppsCubit.maxSeen);
    await cubit.close();
  });

  test('loading again does not listen twice', () async {
    final cubit = TvAppsCubit(repository: repository);
    when(() => repository.foreground()).thenAnswer((_) => const Stream.empty());
    await cubit.load();
    await cubit.load();
    await cubit.close();
  });
}
