import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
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

  blocTest<RemoteModeCubit, RemoteMode>(
    'a connection starts in the mode that suits the host',
    build: RemoteModeCubit.new,
    act: (cubit) => cubit.startFor(HostKind.tv, RemoteMode.values),
    expect: () => [RemoteMode.remote],
  );

  blocTest<RemoteModeCubit, RemoteMode>(
    'a hidden mode gives way to the first one shown',
    build: RemoteModeCubit.new,
    act: (cubit) => cubit
      ..keepVisible(RemoteMode.values)
      ..keepVisible(const [RemoteMode.keyboard]),
    expect: () => [RemoteMode.keyboard],
  );
}
