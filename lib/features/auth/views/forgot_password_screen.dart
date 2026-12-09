import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validator_extension.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/auth_custom_text_field.dart';
import '../../../core/widgets/custom_button.dart';
import '../cubits/password_logic/password_cubit.dart';
import '../cubits/password_logic/password_state.dart';
import 'check_email_screen.dart';
import '../../../l10n/app_localizations.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? v) => v.validateRequired ?? v.validateEmail;

  void _sendCode() {
    if (!_formKey.currentState!.validate()) return;

    final cubit = context.read<PasswordCubit>();

    // نتجاهل الضغط المتكرر أثناء الإرسال
    if (cubit.state is PasswordLoading) return;

    FocusScope.of(context).unfocus();

    cubit.forgotPassword(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);

    final isSmallWidth = MediaQuery.of(context).size.width < 360;
    final horizontalPadding = isSmallWidth ? 20.0 : 32.0;

    return BlocListener<PasswordCubit, PasswordState>(
      listenWhen: (_, __) => route?.isCurrent ?? false,
      listener: (context, state) {
        if (state is PasswordResetEmailSent) {
          Get.to(() => CheckEmailScreen(email: state.email));
        } else if (state is PasswordFailure) {
          AppToast.show(context, state.message);
        }
      },
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            child: Column(
              children: [
                // Back button
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: InkWell(
                      onTap: () => Get.back(),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),

                // Content (scrollable)
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 8,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Form(
                          key: _formKey,
                          autovalidateMode:
                          AutovalidateMode.onUserInteraction,
                          child: Column(
                            spacing: 16,
                            children: [
                              // Logo
                              Image.asset(
                                AppAssets.logo,
                                height: 120,
                                fit: BoxFit.contain,
                              ),

                              // Lock icon
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.iconDisc,
                                  border: Border.all(
                                    color: AppColors.primary,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.lock_outline,
                                  size: 32,
                                  color: AppColors.secondary,
                                ),
                              ),

                              // Title
                              Text(
                                AppLocalizations.of(context)!.forgotPassword,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.h1.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),

                              // Description
                              Text(
                                AppLocalizations.of(context)!.forgotPasswordDesc,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodySecondary,
                              ),

                              // Email
                              AuthTextField(
                                label: AppLocalizations.of(context)!.email,
                                hintText: AppLocalizations.of(context)!.emailHint,
                                controller: _controller,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _sendCode(),
                                validator: _validate,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Send Link + Back to Login (pinned to the bottom)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    8,
                    horizontalPadding,
                    20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 16,
                        children: [
                          BlocBuilder<PasswordCubit, PasswordState>(
                            builder: (context, state) {
                              final loading = state is PasswordLoading;

                              return CustomButton(
                                label: AppLocalizations.of(context)!.sendLink,
                                isLoading: loading,
                                onPressed: _sendCode,
                              );
                            },
                          ),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.rememberedPassword,
                                style: AppTextStyles.bodySecondary,
                              ),
                              GestureDetector(
                                onTap: () => Get.back(),
                                child: Text(
                                  AppLocalizations.of(context)!.backToLogin,
                                  style:
                                  AppTextStyles.bodySecondary.copyWith(
                                    color: AppColors.primary,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
