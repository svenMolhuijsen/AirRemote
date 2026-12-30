import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/usecases/send_media_input.dart';
import 'package:air_remote/features/remote/presentation/cubit/seek_cubit.dart';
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

  SeekCubit build() => SeekCubit(sendMediaInput: SendMediaInput(input));

  test('a short press spools and skips nothing', () {
    fakeAsync((async) {
      final cubit = build()..start(SeekDirection.forward);
      async.flushMicrotasks();
      expect(cubit.state, const SeekState(direction: SeekDirection.forward));
      verify(() => input.pressMedia(MediaKey.fastForward)).called(1);

      async.elapse(const Duration(seconds: 1));
      cubit.end();
      async.elapse(SeekCubit.holdToSkip);
      expect(cubit.state, const SeekState());
      verifyNever(() => input.pressMedia(MediaKey.next));
    });
  });

  test('held for three seconds it skips a track', () {
    fakeAsync((async) {
      final cubit = build()..start(SeekDirection.back);
      async.flushMicrotasks();
      verify(() => input.pressMedia(MediaKey.rewind)).called(1);

      async.elapse(SeekCubit.holdToSkip);
      expect(
        cubit.state,
        const SeekState(direction: SeekDirection.back, skipped: true),
      );
      verify(() => input.pressMedia(MediaKey.previous)).called(1);

      // Holding on does not skip again.
      async.elapse(SeekCubit.holdToSkip * 2);
      verifyNever(() => input.pressMedia(MediaKey.previous));
      cubit.end();
    });
  });

  test('forward skips to the next track; closing stops a hold', () {
    fakeAsync((async) {
      final cubit = build()..start(SeekDirection.forward);
      async.elapse(SeekCubit.holdToSkip);
      verify(() => input.pressMedia(MediaKey.next)).called(1);

      cubit.start(SeekDirection.forward);
      async.flushMicrotasks();
      unawaited(cubit.close());
      async.elapse(SeekCubit.holdToSkip * 2);
      verifyNever(() => input.pressMedia(MediaKey.next));
    });
  });
}
