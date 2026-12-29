import 'package:air_remote/core/flavor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app name and Bluetooth fake per flavor', () {
    const dev = AppConfig(flavor: Flavor.development);
    const staging = AppConfig(flavor: Flavor.staging);
    const production = AppConfig(flavor: Flavor.production);

    expect(dev.appName, 'AirRemote (dev)');
    expect(staging.appName, 'AirRemote (staging)');
    expect(production.appName, 'AirRemote');
    expect(dev.useFakeBluetooth, isTrue);
    expect(staging.useFakeBluetooth, isFalse);
  });
}
