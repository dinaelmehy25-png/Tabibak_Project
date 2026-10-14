import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../session/session_cubit.dart';
import '../session/user_role.dart';
import 'routes.dart';

class AppRouter {
  AppRouter(this._session);
  final SessionCubit _session;

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _CubitListenable(_session),
    redirect: _redirect,
    routes: [
      for (final e in AppRoutes.table.entries)
        GoRoute(
          path: e.key,
          name: e.value,
          // TODO: replace with the real view as each screen is implemented.
          builder: (_, state) => _PlaceholderScreen(name: e.value),
        ),
    ],
  );

  String? _redirect(BuildContext context, GoRouterState state) {
    final s = _session.state;
    final loc = state.matchedLocation;
    final isPublic = AppRoutes.publicRoutes.contains(loc);

    if (s.status == SessionStatus.unknown) {
      return loc == AppRoutes.splash ? null : AppRoutes.splash;
    }
    if (s.status == SessionStatus.unauthenticated) {
      if (loc == AppRoutes.splash) return AppRoutes.accountType;
      return isPublic ? null : AppRoutes.accountType;
    }

    // Authenticated
    final role = s.role!;
    if (isPublic) return role.homeRoute;
    for (final r in UserRole.values) {
      if (loc.startsWith(r.prefix) && r != role) return role.homeRoute;
    }
    return null;
  }
}

class _CubitListenable extends ChangeNotifier {
  _CubitListenable(SessionCubit cubit) {
    _sub = cubit.stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<SessionState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(name)));
}
