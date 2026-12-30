import 'package:air_remote/core/input/remote_mode.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:bloc_test/bloc_test.dart';

void main() {
  const wifi = [RemoteMode.remote, RemoteMode.keyboard];

  blocTest<RemoteModeCubit, RemoteModeState>(
    'selects a mode',
    build: RemoteModeCubit.new,
    act: (cubit) => cubit.select(RemoteMode.gamepad),
    expect: () => [const RemoteModeState(mode: RemoteMode.gamepad)],
  );

  blocTest<RemoteModeCubit, RemoteModeState>(
    'a connection starts in the mode that suits the host, with its tabs',
    build: RemoteModeCubit.new,
    act: (cubit) => cubit.startFor(HostKind.tv, wifi),
    expect: () => [const RemoteModeState(mode: RemoteMode.remote, tabs: wifi)],
  );

  blocTest<RemoteModeCubit, RemoteModeState>(
    'a hidden mode gives way to the first one shown',
    build: RemoteModeCubit.new,
    act: (cubit) => cubit
      ..keepVisible(RemoteMode.values)
      ..keepVisible(const [RemoteMode.keyboard]),
    expect: () => [
      const RemoteModeState(),
      const RemoteModeState(
        mode: RemoteMode.keyboard,
        tabs: [RemoteMode.keyboard],
      ),
    ],
  );

  blocTest<RemoteModeCubit, RemoteModeState>(
    'the TV keyboard opens the keyboard tab, and closing it goes back',
    build: RemoteModeCubit.new,
    act: (cubit) => cubit
      ..startFor(HostKind.tv, wifi)
      ..followTyping(typing: true)
      // Already on the keyboard: no second switch.
      ..followTyping(typing: true)
      ..followTyping(typing: false)
      // Closing again without an automatic switch does nothing.
      ..followTyping(typing: false),
    expect: () => [
      const RemoteModeState(mode: RemoteMode.remote, tabs: wifi),
      const RemoteModeState(mode: RemoteMode.keyboard, tabs: wifi),
      const RemoteModeState(mode: RemoteMode.remote, tabs: wifi),
    ],
  );

  blocTest<RemoteModeCubit, RemoteModeState>(
    'the TV done typing on a keyboard tab opened by hand: the first tab',
    build: RemoteModeCubit.new,
    act: (cubit) => cubit
      ..startFor(HostKind.tv, wifi)
      ..select(RemoteMode.keyboard)
      ..followTyping(typing: false),
    expect: () => [
      const RemoteModeState(mode: RemoteMode.remote, tabs: wifi),
      const RemoteModeState(mode: RemoteMode.keyboard, tabs: wifi),
      const RemoteModeState(mode: RemoteMode.remote, tabs: wifi),
    ],
  );

  blocTest<RemoteModeCubit, RemoteModeState>(
    'without a keyboard tab the TV keyboard changes nothing',
    build: RemoteModeCubit.new,
    act: (cubit) => cubit
      ..startFor(HostKind.tv, const [RemoteMode.remote])
      ..followTyping(typing: true),
    expect: () => [
      const RemoteModeState(mode: RemoteMode.remote, tabs: [RemoteMode.remote]),
    ],
  );
}
