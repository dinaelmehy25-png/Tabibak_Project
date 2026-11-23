import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/storage/hive_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  await HiveService.init();
  // TODO(firebase): run `flutterfire configure`, then enable:
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const TabibakApp());
}
