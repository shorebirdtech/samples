import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'src/app.dart';
import 'src/flights/trips.dart';
import 'src/updates/patch_push.dart';
import 'src/updates/update_controller.dart';

Future<void> main() async {
  // First, before any await: if a patch push's background handler is about
  // to end this process, this tells it the app is opening.
  markUiRunning();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  registerBackgroundPatchHandler();
  final updates = UpdateController();
  runApp(PloverApp(trips: Trips(), updates: updates));
  updates.start();
}
