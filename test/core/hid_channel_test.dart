import 'package:air_remote/core/hid/hid_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const methods = MethodChannel('airremote/hid');
  const scanName = 'airremote/hid/scan';
  const incomingName = 'airremote/hid/incoming';
  const droppedName = 'airremote/hid/dropped';
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(methods, (call) async {
      calls.add(call);
      return switch (call.method) {
        'requestPairing' => '000123',
        'sendReport' => true,
        'makeVisible' => 'A55 van Sven',
        _ => null,
      };
    });
  });

  tearDown(() {
    messenger
      ..setMockMethodCallHandler(methods, null)
      ..setMockStreamHandler(const EventChannel(scanName), null)
      ..setMockStreamHandler(const EventChannel(incomingName), null)
      ..setMockStreamHandler(const EventChannel(droppedName), null);
  });

  test('forwards method calls with their arguments', () async {
    final channel = HidChannel();
    await channel.prepare();
    expect(await channel.requestPairing('AA'), '000123');
    await channel.confirmPairing();
    await channel.disconnect();
    expect(await channel.sendReport(2, Uint8List.fromList([1, 2])), isTrue);
    await channel.openBluetoothSettings();

    expect(calls.map((c) => c.method), [
      'prepare',
      'requestPairing',
      'confirmPairing',
      'disconnect',
      'sendReport',
      'openBluetoothSettings',
    ]);
    expect(calls[1].arguments, {'address': 'AA'});
    expect((calls[4].arguments as Map)['id'], 2);
  });

  test('sendReport is false when the platform returns nothing', () async {
    messenger.setMockMethodCallHandler(methods, (_) async => null);
    expect(await HidChannel().sendReport(1, Uint8List(8)), isFalse);
  });

  test('scan decodes the device list', () {
    messenger.setMockStreamHandler(
      const EventChannel(scanName),
      MockStreamHandler.inline(
        onListen: (_, events) => events.success([
          {'address': 'AA', 'name': 'Laptop'},
        ]),
      ),
    );
    expect(
      HidChannel().scan(),
      emits([
        {'address': 'AA', 'name': 'Laptop'},
      ]),
    );
  });

  test('makeVisible returns the phone name, or empty for nothing', () async {
    expect(await HidChannel().makeVisible(), 'A55 van Sven');
    messenger.setMockMethodCallHandler(methods, (_) async => null);
    expect(await HidChannel().makeVisible(), '');
  });

  test('incoming decodes hosts that connect by themselves', () {
    messenger.setMockStreamHandler(
      const EventChannel(incomingName),
      MockStreamHandler.inline(
        onListen: (_, events) =>
            events.success({'address': 'AA', 'name': 'Mac'}),
      ),
    );
    expect(HidChannel().incoming(), emits({'address': 'AA', 'name': 'Mac'}));
  });

  test('dropped gives the address of a host that hung up', () {
    messenger.setMockStreamHandler(
      const EventChannel(droppedName),
      MockStreamHandler.inline(onListen: (_, events) => events.success('AA')),
    );
    expect(HidChannel().dropped(), emits('AA'));
  });
}
