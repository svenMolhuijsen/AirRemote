import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/known_devices_repository.dart';
import 'package:air_remote/features/pairing/domain/usecases/load_known_devices.dart';
import 'package:air_remote/features/pairing/domain/usecases/save_known_devices.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements KnownDevicesRepository;

void main() {
  late _MockRepository repository;
  late DateTime now;

  setUpAll(() => registerFallbackValue(<KnownDevice>[]));

  setUp(() {
    repository = _MockRepository();
    now = DateTime(2026, 12, 30, 10);
    when(() => repository.save(any())).thenAnswer((_) async {});
  });

  KnownDevicesCubit build() => KnownDevicesCubit(
    loadKnownDevices: LoadKnownDevices(repository),
    saveKnownDevices: SaveKnownDevices(repository),
    now: () => now,
  );

  const laptop = HostDevice(address: 'L', name: 'Laptop');
  const tv = HostDevice(address: 'T', name: 'TV', kind: HostKind.tv);

  test('loads the saved devices, the last used first', () async {
    when(() => repository.load()).thenAnswer(
      (_) async => [
        KnownDevice(host: laptop, lastUsed: DateTime(2026)),
        KnownDevice(host: tv, lastUsed: DateTime(2026, 6)),
      ],
    );
    final cubit = build();
    await cubit.load();
    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.last?.host, tv);
    expect(cubit.state.devices.map((d) => d.host), [tv, laptop]);
  });

  test('remembering adds a device or moves it to the front', () {
    final cubit = build()..remember(laptop);
    now = now.add(const Duration(minutes: 1));
    cubit.remember(tv);
    expect(cubit.state.devices.map((d) => d.host.address), ['T', 'L']);
    expect(cubit.state.devices.first.host.paired, isTrue);
    expect(cubit.state.loaded, isFalse);

    now = now.add(const Duration(minutes: 1));
    cubit.remember(laptop);
    expect(cubit.state.devices.map((d) => d.host.address), ['L', 'T']);
    expect(cubit.state.devices, hasLength(2));
    verify(() => repository.save(any())).called(3);
  });

  test('what a TV told is kept, and its clearest name shown', () {
    const wifiTv = HostDevice(address: 'W', name: 'TV', kind: HostKind.tv);
    final cubit = build()
      ..remember(
        wifiTv.describedAs(platform: 'Google TV', model: 'Google Chromecast'),
      )
      // A later connection that did not get to tell.
      ..remember(wifiTv);
    final kept = cubit.state.devices.single;
    expect(kept.host.platform, 'Google TV');
    expect(kept.host.model, 'Google Chromecast');
    expect(kept.name, 'Google TV');
    expect(cubit.state.nameOf(wifiTv), 'Google TV');
    cubit.rename('W', 'Woonkamer');
    expect(cubit.state.nameOf(wifiTv), 'Woonkamer');
    expect(cubit.state.nameOf(laptop), 'Laptop');
  });

  test('a name of its own is kept, and empty gives the old one back', () {
    final cubit = build()
      ..remember(tv)
      ..rename('T', '  Woonkamer  ');
    expect(cubit.state.last?.name, 'Woonkamer');

    // A new connection keeps the name.
    now = now.add(const Duration(minutes: 1));
    cubit.remember(tv);
    expect(cubit.state.last?.name, 'Woonkamer');

    cubit.rename('T', '   ');
    expect(cubit.state.last?.name, 'TV');
    expect(cubit.state.last?.label, isNull);
  });

  test('renaming one leaves the others alone; remove takes it out', () {
    final cubit = build()
      ..remember(laptop)
      ..remember(tv)
      ..rename('L', 'Work');
    expect(cubit.state.devices.map((d) => d.name).toSet(), {'Work', 'TV'});

    cubit.remove('L');
    expect(cubit.state.devices.map((d) => d.host.address), ['T']);
    cubit.remove('T');
    expect(cubit.state.last, isNull);
  });
}
