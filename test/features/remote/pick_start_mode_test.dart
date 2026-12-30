import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/domain/usecases/pick_start_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pick = PickStartMode();
  const all = RemoteMode.values;

  final cases = <(HostKind, List<RemoteMode>, RemoteMode)>[
    (HostKind.tv, all, RemoteMode.remote),
    (HostKind.computer, all, RemoteMode.pointer),
    (HostKind.phone, all, RemoteMode.pointer),
    // The preferred tab is hidden: the first one shown.
    (
      HostKind.tv,
      [RemoteMode.pointer, RemoteMode.keyboard],
      RemoteMode.pointer,
    ),
    (HostKind.computer, [RemoteMode.gamepad], RemoteMode.gamepad),
  ];
  for (final (kind, visible, expected) in cases) {
    test(
      '${kind.name} with ${visible.map((m) => m.name)} -> ${expected.name}',
      () {
        expect(pick(kind: kind, visible: visible), expected);
      },
    );
  }
}
