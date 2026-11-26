// Tabibak admin (Flutter Web) entry point:
//   flutter run -d chrome -t lib/admin_main.dart
// Uses the Web app "Tabibak Admin" of the same Firebase project.
// It must not import AuthCubit, HiveService, google_sign_in or dart:io.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'admin_firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/cubits/admin_cubit.dart';
import 'features/admin/views/admin_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: AdminFirebaseOptions.web);
  runApp(const TabibakAdminApp());
}

class TabibakAdminApp extends StatelessWidget {
  const TabibakAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'طبيبك - الأدمن',
      theme: AppTheme.light,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: BlocProvider(
        create: (_) => AdminCubit()..start(),
        child: const AdminGate(),
      ),
    );
  }
}
