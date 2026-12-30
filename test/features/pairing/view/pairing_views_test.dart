import 'package:air_remote/app/view/home_gate.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/confirm_pairing_page.dart';
import 'package:air_remote/features/pairing/presentation/view/connecting_page.dart';
import 'package:air_remote/features/pairing/presentation/view/scan_page.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/features/settings/presentation/view/settings_page.dart';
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

    testWidgets('shows that nothing was found', (tester) async {
      when(() => mocks.scan.state).thenReturn(const HostScanSuccess([]));
      await tester.pumpScreen(mocks, const ScanPage());
      expect(find.text('No laptops or TVs found nearby.'), findsOneWidget);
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

    testWidgets('opens the settings', (tester) async {
      await tester.pumpScreen(mocks, const ScanPage());
      await tester.tap(find.byIcon(PhosphorIconsRegular.gear));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SettingsPage), findsOneWidget);
    });

    testWidgets('your devices come first, the last one on top', (tester) async {
      const older = HostDevice(address: 'A1', name: 'Older', paired: true);
      const last = HostDevice(address: 'A2', name: 'Last', paired: true);
      const fresh = HostDevice(address: 'B1', name: 'Fresh');
      when(() => mocks.scan.state)
          .thenReturn(const HostScanSuccess([older, fresh, last]));
      when(
        () => mocks.settings.state,
      ).thenReturn(const SettingsState(settings: AppSettings(lastHost: last)));
      await tester.pumpScreen(mocks, const ScanPage());

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Your devices'), lessThan(top('Last')));
      expect(top('Last'), lessThan(top('Older')));
      expect(top('Older'), lessThan(top('New devices')));
      expect(top('New devices'), lessThan(top('Fresh')));
      expect(find.text('Last used'), findsOneWidget);
    });

    testWidgets('without known devices only new ones show', (tester) async {
      when(() => mocks.scan.state)
          .thenReturn(const HostScanSuccess([testHost]));
      await tester.pumpScreen(mocks, const ScanPage());
      expect(find.text('Your devices'), findsNothing);
      expect(find.text('New devices'), findsOneWidget);
    });

    testWidgets('only known devices: nothing new nearby', (tester) async {
      when(() => mocks.scan.state).thenReturn(
        const HostScanSuccess([
          HostDevice(address: 'A1', name: 'Mine', paired: true),
        ]),
      );
      await tester.pumpScreen(mocks, const ScanPage());
      expect(find.text('Your devices'), findsOneWidget);
      expect(find.text('No laptops or TVs found nearby.'), findsOneWidget);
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
        await tester.pumpScreen(mocks, const HomeGate());
        expect(find.byType(page), findsOneWidget);
      });
    }
  });
}
