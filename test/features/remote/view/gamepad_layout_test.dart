import 'package:air_remote/core/input/remote_mode.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_parts.dart';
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
    when(() => mocks.mode.state).thenReturn(RemoteModeState(mode: mode));
    return tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
  }

  testWidgets('draws the controller sideways without moving the screen', (
    tester,
  ) async {
    await pumpRemote(tester, RemoteMode.gamepad);

    // No rotation and no hidden system bars: the app bar and the tabs stay.
    expect(chrome, isEmpty);
    expect(find.text('Lappy'), findsOneWidget);
    expect(find.byType(UnaTabBar<RemoteMode>), findsOneWidget);

    final turned = tester.widget<RotatedBox>(
      find.ancestor(of: find.text('LB'), matching: find.byType(RotatedBox)),
    );
    expect(turned.quarterTurns, 1);

    await tester.pumpWidget(const SizedBox());
    expect(chrome, isEmpty);
  });

  testWidgets('the controller sits in the middle of the panel', (tester) async {
    await pumpRemote(tester, RemoteMode.gamepad);
    final panel = tester.getRect(find.byType(GamepadPanel));
    final body = tester.getRect(find.byKey(GamepadPanel.bodyKey));
    expect(body.center.dx, moreOrLessEquals(panel.center.dx, epsilon: 0.5));
    expect(body.center.dy, moreOrLessEquals(panel.center.dy, epsilon: 0.5));
  });

  testWidgets('the keyboard stays upright', (tester) async {
    await pumpRemote(tester, RemoteMode.keyboard);
    expect(
      find.ancestor(of: find.text('Esc'), matching: find.byType(RotatedBox)),
      findsNothing,
    );
  });

  testWidgets('face buttons carry their colour and fill when held', (
    tester,
  ) async {
    when(() => mocks.gamepad.state)
        .thenReturn({GamepadButton.a, GamepadButton.l1});
    await pumpRemote(tester, RemoteMode.gamepad);

    final green = UnaChartPalette.green.light.first;
    final red = UnaChartPalette.red.light.first;
    GamepadKey keyOf(String label) => tester.widget<GamepadKey>(
      find.ancestor(of: find.text(label), matching: find.byType(GamepadKey)),
    );
    Color fillOf(String label) {
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byWidget(keyOf(label)),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return (box.decoration as BoxDecoration).color!;
    }

    // A is held: filled green. B is not: a light red tint.
    expect(keyOf('A').color, green);
    expect(keyOf('A').held, isTrue);
    expect(fillOf('A'), green);
    expect(keyOf('B').color, red);
    expect(fillOf('B'), red.withValues(alpha: .14));
    // The shoulders stay neutral: primary while held, muted at rest.
    expect(keyOf('LB').color, isNull);
    final scheme = UnaTheme.of(tester.element(find.text('LB'))).colorScheme;
    expect(fillOf('LB'), scheme.primary);
    expect(fillOf('RB'), scheme.muted);
  });
}
