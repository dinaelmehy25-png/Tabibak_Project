import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import 'core/localization/locale_cubit.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/cubits/auth_session_helper.dart';
import 'features/auth/cubits/login_logic/login_cubit.dart';
import 'features/auth/cubits/password_logic/password_cubit.dart';
import 'features/auth/cubits/register_logic/register_cubit.dart';
import 'features/auth/cubits/session_logic/session_cubit.dart';
import 'features/auth/views/splash_screen.dart';
import 'l10n/app_localizations.dart';

class TabibakApp extends StatelessWidget {
  const TabibakApp({super.key});

  @override
  Widget build(BuildContext context) {
    // أداة الجلسة واحدة ومشتركة بين كيوبتات الأوث
    final session = AuthSessionHelper();

    return MultiBlocProvider(
      providers: [
        // لغة التطبيق: واحدة محفوظة، وكل الشاشات بتتبدّل معاها
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(create: (_) => LoginCubit(session: session)),
        BlocProvider(create: (_) => RegisterCubit(session: session)),
        BlocProvider(create: (_) => PasswordCubit()),
        BlocProvider(create: (_) => SessionCubit(session: session)),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) => GetMaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const SplashScreen(),
          // اللغة من LocaleCubit (عربي RTL / English LTR) والاتجاه بيتبدّل معاها
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
  }
}
