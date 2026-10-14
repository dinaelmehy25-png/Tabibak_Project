import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/session/session_cubit.dart';
import 'core/theme/app_theme.dart';

class TabibakApp extends StatefulWidget {
  const TabibakApp({super.key});

  @override
  State<TabibakApp> createState() => _TabibakAppState();
}

class _TabibakAppState extends State<TabibakApp> {
  late final SessionCubit _session = sl<SessionCubit>()..restore();
  late final _router = AppRouter(_session).router;

  @override
  void dispose() {
    _session.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _session,
      child: MaterialApp.router(
        title: 'طبيبك',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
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
