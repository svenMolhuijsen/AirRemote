import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../../helpers/helpers.dart';

void main() {
  late Mocks mocks;
  late List<MethodCall> chrome;

  setUp(() {
    mocks = Mocks();
    chrome = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          const watched = {
            'SystemChrome.setPreferredOrientations',
            'SystemChrome.setEnabledSystemUIMode',
          };
          if (watched.contains(call.method)) chrome.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> pumpRemote(WidgetTester tester, RemoteMode mode) {
    when(() => mocks.mode.state).thenReturn(mode);
    return tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
  }

  testWidgets('turns sideways and full screen, and back on leaving', (
    tester,
  ) async {
    await pumpRemote(tester, RemoteMode.gamepad);
    expect(chrome.map((c) => [c.method, c.arguments]).toList(), [
      [
        'SystemChrome.setPreferredOrientations',
        ['DeviceOrientation.landscapeLeft', 'DeviceOrientation.landscapeRight'],
      ],
      ['SystemChrome.setEnabledSystemUIMode', 'SystemUiMode.immersiveSticky'],
    ]);
    // The app bar makes room for the controller; the mode switch stays.
    expect(find.text('Lappy'), findsNothing);
    expect(find.byType(UnaSegmentedControl<RemoteMode>), findsOneWidget);

    chrome.clear();
    await tester.pumpWidget(const SizedBox());
    expect(chrome.map((c) => [c.method, c.arguments]).toList(), [
      [
        'SystemChrome.setPreferredOrientations',
        ['DeviceOrientation.portraitUp'],
      ],
      ['SystemChrome.setEnabledSystemUIMode', 'SystemUiMode.edgeToEdge'],
    ]);
  });

  testWidgets('other modes keep the app bar', (tester) async {
    await pumpRemote(tester, RemoteMode.trackpad);
    expect(find.text('Lappy'), findsOneWidget);
    expect(chrome, isEmpty);
  });

  testWidgets('face buttons carry their colour and fill when held', (
    tester,
  ) async {
    when(() => mocks.gamepad.state)
        .thenReturn({GamepadButton.a, GamepadButton.l1});
    await pumpRemote(tester, RemoteMode.gamepad);

    final green = UnaChartPalette.green.light.first;
    final red = UnaChartPalette.red.light.first;
    UnaButtonTheme? styleOf(String label) => tester
        .widget<UnaButton>(
          find.ancestor(of: find.text(label), matching: find.byType(UnaButton)),
        )
        .style;

    // A is held: filled green. B is not: outline with a red label.
    expect(styleOf('A')?.backgroundColor, green);
    expect(styleOf('B')?.backgroundColor, isNull);
    expect(styleOf('B')?.foregroundColor, red);
    // The shoulders and the D-pad stay neutral, held or not.
    expect(styleOf('L1'), isNull);
    expect(styleOf('R1'), isNull);
  });
}
