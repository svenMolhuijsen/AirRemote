import 'package:air_remote/features/pairing/domain/usecases/make_phone_visible.dart';
import 'package:air_remote/features/pairing/presentation/cubit/visibility_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  late MockPairingRepository repository;

  setUp(() => repository = MockPairingRepository());

  VisibilityCubit build() =>
      VisibilityCubit(makePhoneVisible: MakePhoneVisible(repository));

  test('counts down while visible, then stops by itself', () {
    when(() => repository.makePhoneVisible()).thenAnswer((_) async => 'A55');
    fakeAsync((async) {
      final cubit = build();
      cubit.makeVisible().ignore();
      async.flushMicrotasks();
      expect(
        cubit.state,
        const VisibilityState(name: 'A55', left: VisibilityCubit.duration),
      );
      expect(cubit.state.visible, isTrue);
      async.elapse(const Duration(seconds: 1));
      expect(
        cubit.state.left,
        VisibilityCubit.duration - const Duration(seconds: 1),
      );
      async.elapse(VisibilityCubit.duration);
      expect(cubit.state, const VisibilityState());
      expect(cubit.state.visible, isFalse);
      cubit.close().ignore();
      async.flushMicrotasks();
    });
  });

  test('asking again restarts the countdown', () {
    when(() => repository.makePhoneVisible()).thenAnswer((_) async => 'A55');
    fakeAsync((async) {
      final cubit = build();
      cubit.makeVisible().ignore();
      async.elapse(const Duration(seconds: 30));
      cubit.makeVisible().ignore();
      async.flushMicrotasks();
      expect(cubit.state.left, VisibilityCubit.duration);
      cubit.stop();
      expect(cubit.state, const VisibilityState());
      cubit.close().ignore();
      async.flushMicrotasks();
    });
  });

  blocTest<VisibilityCubit, VisibilityState>(
    'remembers a refusal',
    setUp: () =>
        when(() => repository.makePhoneVisible())
            .thenAnswer((_) async => throw Exception('no')),
    build: build,
    act: (cubit) => cubit.makeVisible(),
    expect: () => [const VisibilityState(refused: true)],
  );
}
