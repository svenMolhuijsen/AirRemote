import 'package:air_remote/app/app.dart';
import 'package:air_remote/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
