import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/cubits/auth_session_helper.dart';
import 'features/auth/cubits/login_logic/login_cubit.dart';
import 'features/auth/cubits/password_logic/password_cubit.dart';
import 'features/auth/cubits/register_logic/register_cubit.dart';
import 'features/auth/cubits/session_logic/session_cubit.dart';
import 'features/auth/views/splash_screen.dart';

class TabibakApp extends StatelessWidget {
  const TabibakApp({super.key});

  @override
  Widget build(BuildContext context) {
    // أداة الجلسة واحدة ومشتركة بين كيوبتات الأوث
    final session = AuthSessionHelper();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LoginCubit(session: session)),
        BlocProvider(create: (_) => RegisterCubit(session: session)),
        BlocProvider(create: (_) => PasswordCubit()),
        BlocProvider(create: (_) => SessionCubit(session: session)),
      ],
      child: GetMaterialApp(
        title: 'طبيبك',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
        // Arabic first (RTL). English screens keep LTR through the locale.
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          // TODO: add AppLocalizations.delegate after `flutter gen-l10n`.
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}