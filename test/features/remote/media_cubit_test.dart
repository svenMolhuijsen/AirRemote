import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/usecases/send_media_input.dart';
import 'package:air_remote/features/remote/presentation/cubit/media_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  late MockRemoteInputRepository input;

  setUpAll(() => registerFallbackValue(MediaKey.mute));

  setUp(() {
    input = MockRemoteInputRepository();
    when(() => input.pressMedia(any())).thenAnswer((_) async {});
  });

  blocTest<MediaCubit, MediaKey?>(
    'sends a media key and remembers it',
    build: () => MediaCubit(sendMediaInput: SendMediaInput(input)),
    act: (cubit) => cubit
      ..press(MediaKey.playPause)
      ..press(MediaKey.volumeUp),
    expect: () => [MediaKey.playPause, MediaKey.volumeUp],
    verify: (_) {
      verify(() => input.pressMedia(MediaKey.playPause)).called(1);
      verify(() => input.pressMedia(MediaKey.volumeUp)).called(1);
    },
  );

  test('a held key repeats until it is let go', () {
    fakeAsync((async) {
      final cubit = MediaCubit(sendMediaInput: SendMediaInput(input))
        ..hold(MediaKey.volumeUp);
      async.flushMicrotasks();
      verify(() => input.pressMedia(MediaKey.volumeUp)).called(1);

      // Nothing more before the repeat delay, then one every interval.
      async.elapse(MediaCubit.repeatDelay - const Duration(milliseconds: 1));
      verifyNever(() => input.pressMedia(MediaKey.volumeUp));
      async.elapse(
        const Duration(milliseconds: 1) + MediaCubit.repeatInterval * 2,
      );
      verify(() => input.pressMedia(MediaKey.volumeUp)).called(3);

      cubit.release();
      async.elapse(MediaCubit.repeatInterval * 5);
      verifyNever(() => input.pressMedia(MediaKey.volumeUp));

      // Holding again starts over; closing stops it.
      cubit.hold(MediaKey.volumeDown);
      async.flushMicrotasks();
      unawaited(cubit.close());
      async.elapse(MediaCubit.repeatDelay * 3);
      verify(() => input.pressMedia(MediaKey.volumeDown)).called(1);
    });
  });
}
