import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:bloc_test/bloc_test.dart';

void main() {
  blocTest<RemoteModeCubit, RemoteMode>(
    'selects a mode',
    build: RemoteModeCubit.new,
    act: (cubit) => cubit.select(RemoteMode.gamepad),
    expect: () => [RemoteMode.gamepad],
  );
}
