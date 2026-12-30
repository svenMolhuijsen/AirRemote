import 'dart:async';

import 'package:air_remote/core/googletv/google_tv_client.dart';
import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/remote/data/datasources/microphone.dart';
import 'package:air_remote/features/remote/data/repositories/voice_repository_impl.dart';
import 'package:air_remote/features/remote/domain/entities/voice_start.dart';
import 'package:air_remote/features/remote/domain/repositories/voice_repository.dart';
import 'package:air_remote/features/remote/domain/usecases/talk_to_tv.dart';
import 'package:air_remote/features/remote/presentation/cubit/voice_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLink extends Mock implements GoogleTvLink;

class _MockMicrophone extends Mock implements Microphone;

class _MockVoice extends Mock implements GoogleTvVoice;

class _MockRepository extends Mock implements VoiceRepository;

void main() {
  group('VoiceRepositoryImpl', () {
    late _MockLink link;
    late _MockMicrophone microphone;
    late _MockVoice voice;
    late StreamController<List<int>> audio;

    setUp(() {
      link = _MockLink();
      microphone = _MockMicrophone();
      voice = _MockVoice();
      audio = StreamController<List<int>>();
      when(() => link.isConnected).thenReturn(true);
      when(() => link.startVoice()).thenAnswer((_) async => voice);
      when(() => microphone.allow()).thenAnswer((_) async => true);
      when(() => microphone.start(sampleRate: any(named: 'sampleRate')))
          .thenAnswer((_) async => audio.stream);
      when(() => microphone.stop()).thenAnswer((_) async {});
      when(() => voice.add(any())).thenAnswer((_) async {});
      when(() => voice.close()).thenAnswer((_) async {});
    });

    tearDown(() => unawaited(audio.close()));

    test('streams the microphone at 8 kHz to the TV, then sends it', () async {
      final repository = VoiceRepositoryImpl(
        microphone: microphone,
        link: link,
      );
      expect(await repository.start(), VoiceStart.listening);
      verify(() => microphone.start(sampleRate: 8000)).called(1);
      audio.add([1, 2, 3]);
      await Future<void>.delayed(Duration.zero);
      verify(() => voice.add([1, 2, 3])).called(1);
      await repository.stop();
      verify(() => microphone.stop()).called(1);
      verify(() => voice.close()).called(1);
      // Stopping again does nothing.
      await repository.stop();
      verifyNever(() => voice.close());
    });

    test('no TV over Wi-Fi, or not connected: unavailable', () async {
      expect(
        await VoiceRepositoryImpl(microphone: microphone).start(),
        VoiceStart.unavailable,
      );
      when(() => link.isConnected).thenReturn(false);
      expect(
        await VoiceRepositoryImpl(microphone: microphone, link: link).start(),
        VoiceStart.unavailable,
      );
    });

    test('a refused microphone is denied', () async {
      when(() => microphone.allow()).thenAnswer((_) async => false);
      expect(
        await VoiceRepositoryImpl(microphone: microphone, link: link).start(),
        VoiceStart.denied,
      );
    });

    test('a TV without voice search is unavailable', () async {
      when(() => link.startVoice())
          .thenAnswer((_) async => throw Exception('no voice'));
      expect(
        await VoiceRepositoryImpl(microphone: microphone, link: link).start(),
        VoiceStart.unavailable,
      );
      when(() => link.startVoice()).thenAnswer((_) async => null);
      expect(
        await VoiceRepositoryImpl(microphone: microphone, link: link).start(),
        VoiceStart.unavailable,
      );
      verifyNever(() => microphone.start(sampleRate: any(named: 'sampleRate')));
    });
  });

  group('VoiceCubit', () {
    late _MockRepository repository;

    setUp(() {
      repository = _MockRepository();
      when(() => repository.start())
          .thenAnswer((_) async => VoiceStart.listening);
      when(() => repository.stop()).thenAnswer((_) async {});
    });

    VoiceCubit build() => VoiceCubit(talk: TalkToTv(repository));

    blocTest<VoiceCubit, VoiceState>(
      'listens while held, sends on release',
      build: build,
      act: (cubit) async {
        await cubit.hold();
        await cubit.release();
      },
      expect: () => [VoiceState.listening, VoiceState.idle],
      verify: (_) => verify(() => repository.stop()).called(1),
    );

    blocTest<VoiceCubit, VoiceState>(
      'let go before the TV was ready: sends at once',
      build: build,
      act: (cubit) async {
        final holding = cubit.hold();
        await cubit.release();
        await holding;
      },
      expect: () => [VoiceState.listening, VoiceState.idle],
    );

    for (final (start, state) in [
      (VoiceStart.denied, VoiceState.denied),
      (VoiceStart.unavailable, VoiceState.unavailable),
    ]) {
      blocTest<VoiceCubit, VoiceState>(
        '${start.name} says why and sends nothing',
        setUp: () =>
            when(() => repository.start()).thenAnswer((_) async => start),
        build: build,
        act: (cubit) async {
          await cubit.hold();
          await cubit.release();
        },
        expect: () => [state],
        verify: (_) => verifyNever(() => repository.stop()),
      );
    }
  });
}
