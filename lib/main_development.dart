import 'package:air_remote/app/app.dart';
import 'package:air_remote/bootstrap.dart';
import 'package:air_remote/core/flavor.dart';

Future<void> main() async {
  await bootstrap(
    () => const App(config: AppConfig(flavor: Flavor.development)),
  );
}
