import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/usecases/send_media_input.dart';
import 'package:air_remote/features/remote/presentation/cubit/media_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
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
}
