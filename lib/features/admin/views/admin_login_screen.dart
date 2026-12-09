import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../cubits/admin_cubit.dart';
import '../cubits/admin_state.dart';
import '../../../l10n/app_localizations.dart';

/// Admin sign-in. Width is limited and centered so it looks right on the web.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _triedSubmit = false;

  /// Bumped after a failed sign-in so both fields are rebuilt fresh (same
  /// text, new input connection). Cheap guard against a field that shows
  /// focus but ignores the keyboard on the web after an error.
  int _fieldsGen = 0;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _triedSubmit = true);
    if (_email.text.trim().isEmpty || _password.text.isEmpty) return;
    context.read<AdminCubit>().login(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminCubit, AdminState>(
      listenWhen: (a, b) => a.messageId != b.messageId && b.message != null,
      listener: (context, s) {
        if (s.isError && s.session == AdminSession.signedOut) {
          setState(() => _fieldsGen++);
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(s.message!),
            backgroundColor: s.isError ? AppColors.error : null,
          ));
      },
      builder: (context, state) {
        final busy = state.isLoggingIn;
        return Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradient,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: AutofillGroup(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Image.asset(
                            AppAssets.logo,
                            height: 90,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(AppLocalizations.of(context)!.adminSignIn,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySecondary),
                        const SizedBox(height: 24),
                        CustomTextField(
                          key: ValueKey('email$_fieldsGen'),
                          label: AppLocalizations.of(context)!.email,
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          textDirection: TextDirection.ltr,
                          autofillHints: const [AutofillHints.username],
                          onSubmitted: (_) => _passwordFocus.requestFocus(),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          key: ValueKey('pw$_fieldsGen'),
                          label: AppLocalizations.of(context)!.password,
                          controller: _password,
                          focusNode: _passwordFocus,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          textDirection: TextDirection.ltr,
                          autofillHints: const [AutofillHints.password],
                          onSubmitted: (_) => _submit(),
                        ),
                        if (_triedSubmit &&
                            (_email.text.trim().isEmpty ||
                                _password.text.isEmpty))
                          Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(AppLocalizations.of(context)!.enterTheEmailAndPassword,
                                style: TextStyle(
                                    fontSize: 12.5, color: AppColors.error)),
                          ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: busy ? null : _submit,
                          child: busy
                              ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white))
                              : Text(AppLocalizations.of(context)!.signIn),
                        ),
                        if (state.signOutFailed)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: OutlinedButton(
                              onPressed: () =>
                                  context.read<AdminCubit>().logout(),
                              child: Text(AppLocalizations.of(context)!.retrySignOut),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
