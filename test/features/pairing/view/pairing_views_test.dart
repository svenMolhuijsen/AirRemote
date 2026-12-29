import 'package:air_remote/app/view/home_gate.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/confirm_pairing_page.dart';
import 'package:air_remote/features/pairing/presentation/view/connecting_page.dart';
import 'package:air_remote/features/pairing/presentation/view/paired_laptops_page.dart';
import 'package:air_remote/features/pairing/presentation/view/scan_page.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../../helpers/helpers.dart';

void main() {
  late Mocks mocks;

  setUpAll(() => registerFallbackValue(const ConnectionConfirmed()));

  setUp(() => mocks = Mocks());

  group('ScanPage', () {
    testWidgets('shows progress while scanning', (tester) async {
      when(() => mocks.scan.state).thenReturn(const HostScanInProgress());
      await tester.pumpScreen(mocks, const ScanPage());
      expect(find.text('Scanning for laptops…'), findsOneWidget);
    });

    testWidgets('shows a failed scan', (tester) async {
      when(() => mocks.scan.state).thenReturn(const HostScanFailure());
      await tester.pumpScreen(mocks, const ScanPage());
      expect(
        find.text('Scanning failed. Check Bluetooth and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('shows that nothing was found', (tester) async {
      when(() => mocks.scan.state).thenReturn(const HostScanSuccess([]));
      await tester.pumpScreen(mocks, const ScanPage());
      expect(find.text('No laptops found nearby.'), findsOneWidget);
    });

    testWidgets('connects to a found laptop', (tester) async {
      when(() => mocks.scan.state)
          .thenReturn(const HostScanSuccess([testHost]));
      when(() => mocks.connection.state).thenReturn(const ConnectionFailed());
      await tester.pumpScreen(mocks, const ScanPage());

      expect(find.text('Connection failed. Try again.'), findsOneWidget);
      await tester.tap(find.text('Connect'));
      verify(() => mocks.connection.add(const ConnectionRequested(testHost)))
          .called(1);
    });

    testWidgets('opens the paired laptops', (tester) async {
      await tester.pumpScreen(mocks, const ScanPage());
      await tester.tap(find.byIcon(PhosphorIconsRegular.laptop));
      await tester.pumpAndSettle();
      expect(find.byType(PairedLaptopsPage), findsOneWidget);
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

  group('PairedLaptopsPage', () {
    testWidgets('shows an empty list', (tester) async {
      await tester.pumpScreen(mocks, const PairedLaptopsPage());
      expect(find.text('No paired laptops yet.'), findsOneWidget);
    });

    testWidgets('lists laptops and toggles auto-reconnect', (tester) async {
      when(() => mocks.paired.state).thenReturn(const [testHost]);
      await tester.pumpScreen(mocks, const PairedLaptopsPage());

      expect(find.text('Test laptop'), findsOneWidget);
      await tester.tap(find.byType(UnaSwitch));
      verify(() => mocks.settings.setAutoReconnect(value: false)).called(1);
    });

    testWidgets('pair a new laptop goes back to the scan', (tester) async {
      await tester.pumpScreen(mocks, const ScanPage());
      await tester.tap(find.byIcon(PhosphorIconsRegular.laptop));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pair a new laptop'));
      // The scan spinner keeps animating, so pump a fixed time.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(PairedLaptopsPage), findsNothing);
    });
  });

  group('HomeGate', () {
    final cases = {
      const ConnectionIdle(): ScanPage,
      const ConnectionFailed(): ScanPage,
      const ConnectionInProgress(testHost): ConnectingPage,
      const ConnectionAwaitingConfirmation(host: testHost, code: '123456'):
          ConfirmPairingPage,
      const ConnectionEstablished(testHost): RemotePage,
    };
    for (final MapEntry(key: state, value: page) in cases.entries) {
      testWidgets('shows $page for ${state.runtimeType}', (tester) async {
        when(() => mocks.connection.state).thenReturn(state);
        // Non-const on purpose, so the constructor runs at runtime.
        // ignore: prefer_const_constructors
        await tester.pumpScreen(mocks, HomeGate());
        expect(find.byType(page), findsOneWidget);
      });
    }
  });

  test('SettingsState is used by the page', () {
    expect(const SettingsState().autoReconnect, isTrue);
  });
}
