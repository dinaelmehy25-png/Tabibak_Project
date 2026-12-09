import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'admin_firebase_options.dart';
import 'core/localization/locale_cubit.dart';
import 'core/storage/hive_service.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/cubits/admin_cubit.dart';
import 'features/admin/views/admin_gate.dart';
import 'features/admin/views/language_switch.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(options: AdminFirebaseOptions.web);

// LocaleCubit بيقرأ اللغة المحفوظة من Hive، فلازم البوكس يتفتح قبله.
await Hive.initFlutter();
await Hive.openBox(HiveService.session);

runApp(const TabibakAdminApp());
}

class TabibakAdminApp extends StatelessWidget {
const TabibakAdminApp({super.key});

@override
Widget build(BuildContext context) {
return BlocProvider(
create: (_) => LocaleCubit(),
child: BlocBuilder<LocaleCubit, Locale>(
builder: (context, locale) {
return MaterialApp(
debugShowCheckedModeBanner: false,
title: 'طبيبك - الأدمن',
theme: AppTheme.light,
locale: locale,
supportedLocales: const [Locale('ar'), Locale('en')],
localizationsDelegates: const [
AppLocalizations.delegate,
GlobalMaterialLocalizations.delegate,
GlobalWidgetsLocalizations.delegate,
GlobalCupertinoLocalizations.delegate,
],
builder: (context, child) {
return Stack(
children: [
if (child != null) child,
const Positioned(
top: 14,
right: 16,
child: SafeArea(child: LanguageSwitch()),
),
],
);
},
home: BlocProvider(
create: (_) => AdminCubit()..start(),
child: const AdminGate(),
),
);
},
),
);
}
}