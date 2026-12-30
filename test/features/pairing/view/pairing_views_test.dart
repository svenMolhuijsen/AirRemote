import 'dart:async';

import 'package:air_remote/app/view/home_gate.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:air_remote/features/pairing/presentation/cubit/visibility_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/confirm_pairing_page.dart';
import 'package:air_remote/features/pairing/presentation/view/connecting_page.dart';
import 'package:air_remote/features/pairing/presentation/view/enter_code_page.dart';
import 'package:air_remote/features/pairing/presentation/view/home_page.dart';
import 'package:air_remote/features/pairing/presentation/view/scan_page.dart';
import 'package:air_remote/features/pairing/presentation/view/scan_radar.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/settings/presentation/view/settings_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../../helpers/helpers.dart';

void main() {
  late Mocks mocks;

  setUpAll(() => registerFallbackValue(const ConnectionConfirmed()));

  setUp(() => mocks = Mocks());

  group('ScanPage', () {
    testWidgets('scans while open and stops when closed', (tester) async {
      await tester.pumpScreen(mocks, const ScanPage());
      verify(mocks.scan.startScan).called(1);
      await tester.pumpWidget(const SizedBox());
      verify(mocks.scan.stopScan).called(1);
    });

    testWidgets('shows progress while scanning', (tester) async {
      when(() => mocks.scan.state).thenReturn(const HostScanInProgress());
      await tester.pumpScreen(mocks, const ScanPage());
      expect(find.text('Scanning for laptops and TVs…'), findsOneWidget);
    });

    testWidgets('shows a failed scan', (tester) async {
      when(() => mocks.scan.state).thenReturn(const HostScanFailure());
      await tester.pumpScreen(mocks, const ScanPage());
      expect(
        find.text('Scanning failed. Check Bluetooth and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('lets a laptop find the phone, with a countdown', (
      tester,
    ) async {
      await tester.pumpScreen(mocks, const ScanPage());
      await tester.tap(find.text('Let a laptop find this phone'));
      verify(mocks.visibility.makeVisible).called(1);
    });

    testWidgets('shows how long the phone stays visible', (tester) async {
      when(() => mocks.visibility.state).thenReturn(
        const VisibilityState(name: 'A55', left: Duration(seconds: 102)),
      );
      await tester.pumpScreen(mocks, const ScanPage());
      expect(find.text('Visible as A55 · 1:42'), findsOneWidget);
    });

    testWidgets('says when the phone may not be visible', (tester) async {
      when(() => mocks.visibility.state)
          .thenReturn(const VisibilityState(refused: true));
      await tester.pumpScreen(mocks, const ScanPage());
      expect(find.textContaining('may not be visible'), findsOneWidget);
    });

    testWidgets('closes when a host connects by itself', (tester) async {
      final states = StreamController<ConnectionState>();
      addTearDown(states.close);
      whenListen(
        mocks.connection,
        states.stream,
        initialState: const ConnectionIdle(),
      );
      when(mocks.visibility.stop).thenReturn(null);
      await tester.pumpScreen(mocks, const HomePage());
      await tester.tap(find.text('Add'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ScanPage), findsOneWidget);

      states.add(const ConnectionEstablished(testHost));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ScanPage), findsNothing);
      verify(mocks.visibility.stop).called(1);
    });

    testWidgets('keeps searching while nothing is found', (tester) async {
      when(() => mocks.scan.state).thenReturn(const HostScanSuccess([]));
      await tester.pumpScreen(mocks, const ScanPage());
      expect(find.byType(ScanRadar), findsOneWidget);
      expect(find.text('Scanning for laptops and TVs…'), findsOneWidget);
    });

    testWidgets('lists found devices, paired ones marked, and connects', (
      tester,
    ) async {
      const known = HostDevice(address: 'K', name: 'Known', paired: true);
      when(() => mocks.scan.state)
          .thenReturn(const HostScanSuccess([testHost, known]));
      await tester.pumpScreen(mocks, const HomePage());
      await tester.tap(find.text('Add'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Paired'), findsOneWidget);

      await tester.tap(find.text('Connect').first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verify(() => mocks.connection.add(const ConnectionRequested(testHost)))
          .called(1);
      // Back on the start page, which follows the connection.
      expect(find.byType(ScanPage), findsNothing);
    });
  });

  group('HomePage', () {
    final now = DateTime(2026, 12, 30);
    KnownDevice device(String name, {HostKind kind = HostKind.computer}) =>
        KnownDevice(
          host: HostDevice(address: name, name: name, kind: kind),
          lastUsed: now,
        );

    testWidgets('without devices it asks to find one', (tester) async {
      when(() => mocks.known.state)
          .thenReturn(const KnownDevicesState(loaded: true));
      await tester.pumpScreen(mocks, const HomePage());
      expect(find.textContaining('No devices yet'), findsOneWidget);
      // The Add tile is the way to a first device.
      expect(find.text('Add'), findsOneWidget);
      expect(
        find.text('Tap to connect · hold to rename or remove'),
        findsNothing,
      );
      expect(find.textContaining('in Europe'), findsOneWidget);
    });

    testWidgets('a host that did not answer says so', (tester) async {
      when(() => mocks.connection.state)
          .thenReturn(const ConnectionFailed(timedOut: true));
      await tester.pumpScreen(mocks, const HomePage());
      expect(find.textContaining('No answer in time'), findsOneWidget);
      expect(find.text('Connection failed. Try again.'), findsNothing);
    });

    testWidgets('devices are tiles, the last one marked, tap connects', (
      tester,
    ) async {
      final laptop = device('Work laptop');
      final tv = device('Living room', kind: HostKind.tv);
      final phone = device('Pixel', kind: HostKind.phone);
      when(() => mocks.known.state).thenReturn(
        KnownDevicesState(devices: [laptop, tv, phone], loaded: true),
      );
      when(() => mocks.connection.state).thenReturn(const ConnectionFailed());
      await tester.pumpScreen(mocks, const HomePage());

      expect(find.text('Connection failed. Try again.'), findsOneWidget);
      expect(find.text('Last used'), findsOneWidget);
      expect(find.text('TV'), findsOneWidget);
      expect(find.text('Phone'), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.deviceMobile), findsOneWidget);
      final cards = tester.widgetList<UnaCard>(find.byType(UnaCard)).toList();
      expect(cards.first.selected, isTrue);
      expect(cards.last.selected, isFalse);

      await tester.tap(find.text('Living room'));
      verify(() => mocks.connection.add(ConnectionRequested(tv.host)))
          .called(1);
    });

    testWidgets('says when a host closed the connection', (tester) async {
      when(() => mocks.known.state)
          .thenReturn(const KnownDevicesState(loaded: true));
      when(() => mocks.connection.state)
          .thenReturn(const ConnectionLost(testHost));
      await tester.pumpScreen(mocks, const HomePage());
      expect(
        find.text('${testHost.name} closed the connection'),
        findsOneWidget,
      );
    });

    testWidgets('after failures in a row it offers the Bluetooth settings', (
      tester,
    ) async {
      when(() => mocks.known.state)
          .thenReturn(const KnownDevicesState(loaded: true));
      when(() => mocks.connection.state).thenReturn(
        const ConnectionFailed(failures: ConnectionFailed.helpAfter),
      );
      await tester.pumpScreen(mocks, const HomePage());

      expect(find.text('Connecting keeps failing'), findsOneWidget);
      expect(find.text('Connection failed. Try again.'), findsNothing);
      await tester.tap(find.text('Open Bluetooth settings'));
      verify(() => mocks.connection.add(const BluetoothSettingsRequested()))
          .called(1);
    });

    testWidgets('the add tile and the settings open their pages', (
      tester,
    ) async {
      when(() => mocks.known.state)
          .thenReturn(KnownDevicesState(devices: [device('A')], loaded: true));
      await tester.pumpScreen(mocks, const HomePage());
      await tester.tap(find.text('Add'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ScanPage), findsOneWidget);
      Navigator.of(tester.element(find.byType(ScanPage))).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.byIcon(PhosphorIconsRegular.gear));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SettingsPage), findsOneWidget);
    });

    Future<void> openMenu(WidgetTester tester, String name) async {
      when(() => mocks.known.state)
          .thenReturn(KnownDevicesState(devices: [device(name)], loaded: true));
      await tester.pumpScreen(mocks, const HomePage());
      await tester.longPress(find.text(name));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('a long press removes', (tester) async {
      await openMenu(tester, 'Old');
      await tester.tap(find.text('Remove'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verify(() => mocks.known.remove('Old')).called(1);
    });

    testWidgets('a long press renames', (tester) async {
      await openMenu(tester, 'BRAVIA');
      await tester.tap(find.text('Rename'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(EditableText), 'Woonkamer');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verify(() => mocks.known.rename('BRAVIA', 'Woonkamer')).called(1);
    });

    testWidgets('renaming can be cancelled, or saved from the keyboard', (
      tester,
    ) async {
      await openMenu(tester, 'TV');
      await tester.tap(find.text('Rename'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verifyNever(() => mocks.known.rename(any(), any()));

      await tester.longPress(find.text('TV'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Rename'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(EditableText), 'Den');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verify(() => mocks.known.rename('TV', 'Den')).called(1);
    });

    testWidgets('closing the menu does nothing', (tester) async {
      await openMenu(tester, 'Mac');
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verifyNever(() => mocks.known.remove(any()));
    });
  });

  group('EnterCodePage', () {
    testWidgets('sends the code once all six are typed', (tester) async {
      await tester.pumpScreen(mocks, const EnterCodePage(hostName: 'TV'));
      expect(find.text('TV'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).first, 'a1b2c3');
      await tester.pump();
      verify(() => mocks.connection.add(const ConnectionCodeEntered('A1B2C3')))
          .called(1);
    });

    testWidgets('cancel goes back', (tester) async {
      await tester.pumpScreen(mocks, const EnterCodePage(hostName: 'TV'));
      await tester.tap(find.text('Cancel'));
      verify(() => mocks.connection.add(const ConnectionCancelled())).called(1);
    });
  });

  testWidgets('ConnectingPage shows the laptop name', (tester) async {
    await tester.pumpScreen(mocks, const ConnectingPage(hostName: 'Lappy'));
    expect(find.text('Connecting…'), findsOneWidget);
    expect(find.text('Lappy'), findsOneWidget);
  });

  testWidgets('ConfirmPairingPage confirms and cancels', (tester) async {
    await tester.pumpScreen(
      mocks,
      const ConfirmPairingPage(hostName: 'Lappy', code: '123456'),
    );
    expect(find.text('123 456'), findsOneWidget);

    await tester.tap(find.text('It matches'));
    await tester.tap(find.text('Cancel'));
    verify(() => mocks.connection.add(const ConnectionConfirmed())).called(1);
    verify(() => mocks.connection.add(const ConnectionCancelled())).called(1);
  });

  group('HomeGate', () {
    final cases = {
      const ConnectionIdle(): HomePage,
      const ConnectionFailed(): HomePage,
      const ConnectionInProgress(testHost): ConnectingPage,
      const ConnectionAwaitingCode(testHost): EnterCodePage,
      const ConnectionAwaitingConfirmation(host: testHost, code: '123456'):
          ConfirmPairingPage,
      const ConnectionEstablished(testHost): RemotePage,
    };
    for (final MapEntry(key: state, value: page) in cases.entries) {
      testWidgets('shows $page for ${state.runtimeType}', (tester) async {
        when(() => mocks.connection.state).thenReturn(state);
        await tester.pumpScreen(mocks, const HomeGate());
        expect(find.byType(page), findsOneWidget);
      });
    }

    for (final state in [
      const ConnectionInProgress(testHost),
      const ConnectionAwaitingCode(testHost),
      const ConnectionAwaitingConfirmation(host: testHost, code: '123456'),
    ]) {
      testWidgets('back on ${state.runtimeType} cancels', (tester) async {
        when(() => mocks.connection.state).thenReturn(state);
        await tester.pumpScreen(mocks, const HomeGate());
        await tester.binding.handlePopRoute();
        await tester.pump();
        verify(() => mocks.connection.add(const ConnectionCancelled()))
            .called(1);
      });
    }

    testWidgets('back on the start page does not cancel anything', (
      tester,
    ) async {
      await tester.pumpScreen(mocks, const HomeGate());
      await tester.binding.handlePopRoute();
      await tester.pump();
      verifyNever(() => mocks.connection.add(const ConnectionCancelled()));
    });
  });
}
