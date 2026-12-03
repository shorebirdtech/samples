import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'src/build_info.dart';
import 'src/home_page.dart';
import 'src/patch_push.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  registerBackgroundPatchHandler();
  markUiRunning();
  runApp(const SilentPushPatchingApp());
}

class SilentPushPatchingApp extends StatelessWidget {
  const SilentPushPatchingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Silent Push Patching',
      theme: ThemeData(colorSchemeSeed: buildColor),
      home: const HomePage(),
    );
  }
}
