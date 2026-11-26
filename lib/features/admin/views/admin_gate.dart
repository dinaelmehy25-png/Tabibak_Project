import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/admin_cubit.dart';
import '../cubits/admin_state.dart';
import 'admin_login_screen.dart';
import 'doctor_requests_screen.dart';

/// Picks the first screen from the sign-in state: wait, login, or requests.
class AdminGate extends StatelessWidget {
  const AdminGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      buildWhen: (a, b) => a.session != b.session,
      builder: (context, state) {
        switch (state.session) {
          case AdminSession.checking:
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          case AdminSession.signedOut:
            return const AdminLoginScreen();
          case AdminSession.admin:
            return const DoctorRequestsScreen();
        }
      },
    );
  }
}
