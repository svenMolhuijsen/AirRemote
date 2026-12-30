import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/domain/usecases/modes_for_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pick = ModesForLink();
  const all = RemoteMode.values;

  test('Bluetooth keeps every tab the user shows', () {
    expect(pick(HostLink.bluetooth, all), all);
  });

  test('Wi-Fi keeps only the remote and the keyboard', () {
    expect(pick(HostLink.wifi, all), [RemoteMode.remote, RemoteMode.keyboard]);
  });

  test('Wi-Fi keeps the remote when the user hid both', () {
    expect(pick(HostLink.wifi, [RemoteMode.pointer, RemoteMode.gamepad]), [
      RemoteMode.remote,
    ]);
  });
}
