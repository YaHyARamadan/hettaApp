import 'package:hatta/app.dart';
import 'package:hatta/core/di/injection_container.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const HettaApp());
}
