import 'dart:convert';

import 'package:air_remote/app/app.dart';
import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/core/flavor.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:una/una.dart';

import '../../helpers/helpers.dart';

void main() {
  setUpAll(() => registerFallbackValue(testHost));

  // A fresh, empty settings store for every test.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('App', () {
    testWidgets('development flavor runs on the fake Bluetooth', (
      tester,
    ) async {
      await tester.pumpWidget(
        const App(config: AppConfig(flavor: Flavor.development)),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Find devices nearby'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Work laptop'), findsOneWidget);
    });

    testWidgets('a TV starts on the remote', (tester) async {
      const tv = HostDevice(address: 'TV', name: 'TV', kind: HostKind.tv);
      final pairing = MockPairingRepository();
      when(pairing.scanForHosts).thenAnswer((_) => Stream.value([tv]));
      when(() => pairing.requestPairing(tv))
          .thenAnswer((_) async => const NoPrompt());
      when(() => pairing.confirmPairing(code: any(named: 'code')))
          .thenAnswer((_) async {});

      await tester.pumpWidget(
        App(
          config: const AppConfig(flavor: Flavor.staging),
          pairingRepository: pairing,
          remoteInputRepository: MockRemoteInputRepository(),
          motionRepository: MockMotionRepository(),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Find devices nearby'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Connect'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('staging flavor scans through the HID channel', (tester) async {
      final channel = MockHidChannel();
      when(channel.prepare).thenAnswer((_) async {});
      when(channel.scan).thenAnswer(
        (_) => Stream.value([
          {'address': 'AA', 'name': 'Real laptop'},
        ]),
      );
      await tester.pumpWidget(
        App(
          config: const AppConfig(flavor: Flavor.staging),
          hidChannel: channel,
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Find devices nearby'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Real laptop'), findsOneWidget);
    });

    testWidgets('pairs with a laptop and opens the remote', (tester) async {
      final pairing = MockPairingRepository();
      when(pairing.scanForHosts).thenAnswer((_) => Stream.value([testHost]));
      when(() => pairing.requestPairing(testHost))
          .thenAnswer((_) async => const CompareCode('123456'));
      when(() => pairing.confirmPairing(code: any(named: 'code')))
          .thenAnswer((_) async {});
      // The mouse starts the gyro as soon as the remote opens.
      final motion = MockMotionRepository();
      when(motion.gyroscope).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(
        App(
          config: const AppConfig(flavor: Flavor.staging),
          pairingRepository: pairing,
          remoteInputRepository: MockRemoteInputRepository(),
          motionRepository: motion,
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Find devices nearby'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Test laptop'), findsOneWidget);

      // Each step slides in as a carousel; let it settle before tapping.
      const slide = Duration(milliseconds: 400);
      await tester.tap(find.text('Connect'));
      await tester.pump();
      await tester.pump(slide);
      expect(find.text('123 456'), findsOneWidget);

      await tester.tap(find.text('It matches'));
      await tester.pump();
      await tester.pump(slide);
      expect(find.byType(RemotePage), findsOneWidget);

      // Opening each mode creates its cubit.
      await tester.tap(modeTab(PhosphorIconsRegular.gameController));
      await tester.pump();
      await tester.pump(slide);
      expect(find.text('LB'), findsOneWidget);
      await tester.tap(modeTab(PhosphorIconsRegular.television));
      await tester.pump();
      await tester.pump(slide);
      expect(find.text('OK'), findsOneWidget);
      await tester.tap(modeTab(PhosphorIconsRegular.keyboard));
      await tester.pump();
      await tester.pump(slide);
      expect(find.text('Esc'), findsOneWidget);
    });

    testWidgets('reconnects to the last device on start', (tester) async {
      SharedPreferences.setMockInitialValues({
        'devices.known': jsonEncode([
          {
            'address': 'TV',
            'name': 'Living room',
            'kind': 'tv',
            'lastUsed': '2026-12-30T10:00:00.000',
          },
        ]),
        'settings.appearance': 'dark',
      });
      const tv = HostDevice(
        address: 'TV',
        name: 'Living room',
        kind: HostKind.tv,
        paired: true,
      );
      final pairing = MockPairingRepository();
      when(pairing.scanForHosts).thenAnswer((_) => const Stream.empty());
      when(() => pairing.requestPairing(tv))
          .thenAnswer((_) async => const NoPrompt());
      when(() => pairing.confirmPairing(code: any(named: 'code')))
          .thenAnswer((_) async {});

      await tester.pumpWidget(
        App(
          config: const AppConfig(flavor: Flavor.staging),
          pairingRepository: pairing,
          remoteInputRepository: MockRemoteInputRepository(),
          motionRepository: MockMotionRepository(),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 600));

      verify(() => pairing.requestPairing(tv)).called(1);
      // A TV opens on the remote, in the saved dark look.
      expect(find.text('OK'), findsOneWidget);
      expect(
        UnaTheme.of(tester.element(find.text('OK'))).brightness,
        Brightness.dark,
      );
    });

    testWidgets('a TV over Wi-Fi keeps only its tabs as settings change', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'devices.known': jsonEncode([
          {
            'address': '192.168.1.20',
            'name': 'Google TV',
            'kind': 'tv',
            'link': 'wifi',
            'lastUsed': '2026-12-30T10:00:00.000',
          },
        ]),
      });
      const tv = HostDevice(
        address: '192.168.1.20',
        name: 'Google TV',
        kind: HostKind.tv,
        paired: true,
        link: HostLink.wifi,
      );
      final pairing = MockPairingRepository();
      when(pairing.scanForHosts).thenAnswer((_) => const Stream.empty());
      when(() => pairing.requestPairing(tv))
          .thenAnswer((_) async => const NoPrompt());
      when(() => pairing.confirmPairing(code: any(named: 'code')))
          .thenAnswer((_) async {});

      await tester.pumpWidget(
        App(
          config: const AppConfig(flavor: Flavor.staging),
          pairingRepository: pairing,
          remoteInputRepository: MockRemoteInputRepository(),
          motionRepository: MockMotionRepository(),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(UnaTabBar<RemoteMode>), findsOneWidget);
      // The apps sheet lists the known apps.
      await tester.tap(find.byIcon(PhosphorIconsBold.squaresFour));
      await tester.pumpAndSettle();
      expect(find.text('YouTube'), findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      // Hiding the keyboard leaves one tab: no bar any more.
      tester
          .element(find.byType(UnaTabBar<RemoteMode>))
          .read<SettingsCubit>()
          .setModeVisible(RemoteMode.keyboard, visible: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(UnaTabBar<RemoteMode>), findsNothing);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('without reconnect or a last device it waits', (tester) async {
      SharedPreferences.setMockInitialValues({
        'settings.autoReconnect': false,
        'devices.known': jsonEncode([
          {
            'address': 'TV',
            'name': 'Living room',
            'kind': 'tv',
            'lastUsed': '2026-12-30T10:00:00.000',
          },
        ]),
        'settings.appearance': 'light',
      });
      final pairing = MockPairingRepository();
      when(pairing.scanForHosts).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(
        App(
          config: const AppConfig(flavor: Flavor.staging),
          pairingRepository: pairing,
          remoteInputRepository: MockRemoteInputRepository(),
          motionRepository: MockMotionRepository(),
        ),
      );
      await tester.pump();
      await tester.pump();
      verifyNever(() => pairing.requestPairing(any()));
    });
  });
}
