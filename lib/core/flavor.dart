enum Flavor { development, staging, production }

/// Per-flavor configuration, set once in the `main_<flavor>.dart` entrypoints.
class AppConfig {
  const new({required this.flavor});

  final Flavor flavor;

  String get appName => switch (flavor) {
    Flavor.production => 'AirRemote',
    Flavor.staging => 'AirRemote (staging)',
    Flavor.development => 'AirRemote (dev)',
  };

  /// The real Bluetooth stack is not wired up yet; development uses a fake.
  bool get useFakeBluetooth => flavor == Flavor.development;
}
