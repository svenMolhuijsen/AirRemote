import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/keyboard_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_panel.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../../helpers/helpers.dart';

void main() {
  late Mocks mocks;

  setUpAll(() => registerFallbackValue(RemoteMode.pointer));

  setUp(() => mocks = Mocks());

  const settle = Duration(milliseconds: 600);
  Finder strip() => find.byType(PageView);
  double page(WidgetTester tester) =>
      tester.widget<PageView>(strip()).controller!.page!;

  testWidgets('a mode change slides the strip along', (tester) async {
    whenListen(
      mocks.mode,
      Stream.value(RemoteMode.keyboard),
      initialState: RemoteMode.pointer,
    );
    await tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
    await tester.pump(const Duration(milliseconds: 60));
    // Part way: both ends of the strip are on screen.
    expect(page(tester), inExclusiveRange(0, 2));

    await tester.pump(settle);
    expect(page(tester), 2);
    expect(find.byType(KeyboardPanel), findsOneWidget);
    expect(find.byType(PointerPanel), findsNothing);
  });

  testWidgets('a finger on the bar takes the strip along', (tester) async {
    await tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
    final bar = tester.getRect(find.byType(UnaTabBar<RemoteMode>));

    final finger = await tester.startGesture(
      Offset(bar.left + bar.width / 6, bar.center.dy),
    );
    await finger.moveTo(Offset(bar.center.dx, bar.center.dy));
    await tester.pump();
    // The middle of the bar is the middle page.
    expect(page(tester), moreOrLessEquals(1, epsilon: .01));
    expect(find.byType(GamepadPanel), findsOneWidget);

    await finger.moveTo(Offset(bar.right - bar.width / 3, bar.center.dy));
    await tester.pump();
    expect(page(tester), inExclusiveRange(1, 2));

    // The mock keeps the mouse chosen, so the strip springs back to it.
    await finger.up();
    await tester.pump();
    await tester.pump(settle);
    expect(page(tester), 0);
  });

  testWidgets('a cancelled drag on the bar springs back too', (tester) async {
    await tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
    final bar = tester.getRect(find.byType(UnaTabBar<RemoteMode>));
    final finger = await tester.startGesture(
      Offset(bar.left + 10, bar.center.dy),
    );
    await finger.moveTo(Offset(bar.right - 10, bar.center.dy));
    await tester.pump();
    expect(page(tester), greaterThan(1));

    await finger.cancel();
    await tester.pump();
    await tester.pump(settle);
    expect(page(tester), 0);
  });

  testWidgets('a tap on the bar is no drag', (tester) async {
    await tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
    await tester.tap(find.text('Keyboard'));
    await tester.pump();
    verify(() => mocks.mode.select(RemoteMode.keyboard)).called(1);
    // Nothing moved the strip by hand: it waits for the cubit.
    expect(page(tester), 0);
  });

  testWidgets('jumps at once under reduced motion', (tester) async {
    whenListen(
      mocks.mode,
      Stream.value(RemoteMode.gamepad),
      initialState: RemoteMode.pointer,
    );
    await tester.pumpScreen(
      mocks,
      const RemotePage(hostName: 'Lappy'),
      theme: UnaThemeData(motion: Motion.none),
    );
    await tester.pump();
    expect(page(tester), 1);
  });
}
