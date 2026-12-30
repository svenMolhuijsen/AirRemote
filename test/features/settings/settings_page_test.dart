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

  Finder switchFor(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(UnaSwitch));

  /// Flips a switch. This checks the wiring to the cubit; the switch's own
  /// gesture is una's and tested there.
  Future<void> tapSwitch(WidgetTester tester, String label) async {
    final control = tester.widget<UnaSwitch>(switchFor(label));
    control.onChanged!(!control.value);
    await tester.pump();
  }

  testWidgets('every setting goes to the cubit', (tester) async {
    await tester.pumpScreen(mocks, const SettingsPage());

    await tester.tap(find.text('Dark'));
    verify(() => mocks.settings.setAppearance(Appearance.dark)).called(1);

    await tapSwitch(tester, 'Vibration');
    verify(() => mocks.settings.setHaptics(value: false)).called(1);

    await tapSwitch(tester, 'Move with the phone');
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
}
