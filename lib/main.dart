import 'package:flutter/widgets.dart';

import 'app/git_management_app.dart';
import 'injection/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const GitManagementApp());
}
