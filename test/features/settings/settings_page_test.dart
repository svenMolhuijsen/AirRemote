import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/features/settings/presentation/view/settings_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../helpers/helpers.dart';

void main() {
  late Mocks mocks;

  setUpAll(() {
    registerFallbackValue(Appearance.system);
    registerFallbackValue(RemoteMode.pointer);
  });

  setUp(() => mocks = Mocks());

  /// The switch in the row titled [label].
  Finder switchFor(String label) => find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(UnaListTile)),
    matching: find.byType(UnaSwitch),
  );

  /// Flips a switch. This checks the wiring to the cubit; the switch's own
  /// gesture is una's and tested there.
  Future<void> tapSwitch(WidgetTester tester, String label) async {
    final control = tester.widget<UnaSwitch>(switchFor(label));
    control.onChanged!(!control.value);
    await tester.pump();
  }

  testWidgets('every setting goes to the cubit', (tester) async {
    await tester.pumpScreen(mocks, const SettingsPage());

    // Appearance opens a sheet with the three choices.
    expect(find.text('System'), findsOneWidget);
    await tester.tap(find.text('Appearance').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    verify(() => mocks.settings.setAppearance(Appearance.dark)).called(1);

    // Tapping the row flips the switch too.
    await tester.tap(find.text('Vibration'));
    verify(() => mocks.settings.setHaptics(value: false)).called(1);

    await tapSwitch(tester, 'Vibration');
    verify(() => mocks.settings.setHaptics(value: false)).called(1);

    await tapSwitch(tester, 'Air mouse');
    verify(() => mocks.settings.setGyroEnabled(value: false)).called(1);

    await tester.drag(find.byType(UnaSlider), const Offset(60, 0));
    verify(() => mocks.settings.setSensitivity(any())).called(greaterThan(0));

    await tapSwitch(tester, 'Gamepad');
    verify(
      () => mocks.settings.setModeVisible(RemoteMode.gamepad, visible: false),
    ).called(1);

    await tapSwitch(tester, 'Reconnect on start');
    verify(() => mocks.settings.setAutoReconnect(value: false)).called(1);
  });

  testWidgets('the last tab shown cannot be switched off', (tester) async {
    when(() => mocks.settings.state).thenReturn(
      const SettingsState(
        settings: AppSettings(
          hiddenModes: {
            RemoteMode.gamepad,
            RemoteMode.remote,
            RemoteMode.keyboard,
          },
        ),
      ),
    );
    await tester.pumpScreen(mocks, const SettingsPage());
    await Scrollable.ensureVisible(
      tester.element(switchFor('Mouse')),
      alignment: .5,
    );
    expect(tester.widget<UnaSwitch>(switchFor('Mouse')).enabled, isFalse);
    expect(tester.widget<UnaSwitch>(switchFor('Gamepad')).enabled, isTrue);
  });

  testWidgets('a dismissed appearance sheet changes nothing', (tester) async {
    await tester.pumpScreen(mocks, const SettingsPage());
    await tester.tap(find.text('Appearance').last);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    verifyNever(() => mocks.settings.setAppearance(any()));
  });

  testWidgets('shows the sensitivity and the chosen look', (tester) async {
    when(() => mocks.settings.state).thenReturn(
      const SettingsState(
        settings: AppSettings(appearance: Appearance.light, sensitivity: 1.5),
      ),
    );
    await tester.pumpScreen(mocks, const SettingsPage());
    expect(find.text('1.5×'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.sun), findsOneWidget);
  });
}
