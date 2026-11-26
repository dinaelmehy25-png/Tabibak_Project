import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validator_extension.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/auth_custom_text_field.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/social_buttons_row.dart';
import '../models/login_request.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import 'account_type_screen.dart';
import 'forgot_password_screen.dart';
import 'temp_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _remember = false;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // تسجيل الدخول العادي
  void _login() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    context.read<AuthCubit>().login(
      LoginRequest(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        remember: _remember,
      ),
    );
  }

  // تسجيل الدخول باستخدام Google
  void _googleLogin() {
    context.read<AuthCubit>().loginWithGoogle(remember: _remember);
  }

  // تسجيل الدخول باستخدام Facebook
  void _facebookLogin() {
    context.read<AuthCubit>().loginWithFacebook(remember: _remember);
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);

    // Media Query
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    final isSmallWidth = screenWidth < 360;
    final isSmallHeight = screenHeight < 700;

    final horizontalPadding = isSmallWidth ? 20.0 : 30.0;
    final topPadding = isSmallHeight ? 30.0 : 80.0;

    final logoHeight = isSmallHeight ? 100.0 : 152.0;
    final logoWidth = isSmallWidth ? 130.0 : 175.59;

    final itemSpacing = isSmallHeight ? 16.0 : 24.0;

    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Image.asset(
              AppAssets.background,
              fit: BoxFit.cover,
            ),
          ),

          // Responsive content
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: topPadding,
                left: horizontalPadding,
                right: horizontalPadding,
                bottom: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: itemSpacing,
                      children: [
                        // Logo
                        Image.asset(
                          AppAssets.logo,
                          height: logoHeight,
                          width: logoWidth,
                          fit: BoxFit.contain,
                        ),

                        // Email
                        AuthTextField(
                          label: 'البريد الإلكتروني',
                          hintText: 'أدخل البريد الإلكتروني',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          textDirection: TextDirection.ltr,
                          autofillHints: const [AutofillHints.email],
                          validator: (value) =>
                          value.validateRequired ?? value.validateEmail,
                        ),

                        // Password
                        AuthTextField(
                          label: 'كلمة المرور',
                          hintText: 'أدخل كلمة المرور',
                          controller: _passwordController,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onSubmitted: (_) => _login(),
                          // في الدخول كفاية إنه مش فاضي
                          validator: (value) => value.validateRequired,
                        ),

                        // Remember me / Forgot password
                        if (isSmallWidth)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _rememberMeCheckbox(),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: _forgotPassword(),
                              ),
                            ],
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(child: _rememberMeCheckbox()),
                              _forgotPassword(),
                            ],
                          ),

                        // Login button + Auth listener
                        BlocConsumer<AuthCubit, AuthState>(
                          listenWhen: (_, __) => route?.isCurrent ?? false,
                          listener: (context, state) {
                            if (state is AuthFailure) {
                              AppToast.show(context, state.message);
                            } else if (state is AuthPendingApproval) {
                              AppToast.show(context, 'لا يزال حسابك قيد المراجعة');
                            } else if (state is AuthSuccess) {
                              // TODO(after-merge):
                              // Get.offAll(() => state.user.role.homeScreen);
                              Get.offAll(
                                    () => TempHomeScreen(role: state.user.role),
                              );
                            }
                          },
                          builder: (context, state) {
                            final loading = state is AuthLoading;

                            return CustomButton(
                              label: 'تسجيل الدخول',
                              isLoading: loading,
                              onPressed: _login,
                            );
                          },
                        ),

                        // Social login title
                        const Text(
                          'أو تابع باستخدام',
                          style: AppTextStyles.bodySecondary,
                        ),

                        // Social buttons
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            final loading = state is AuthLoading;

                            return SocialButtonsRow(
                              onGoogle: loading ? null : _googleLogin,
                              // null = الزر باهت أثناء التحميل
                              onFacebook: loading ? null : _facebookLogin,
                            );
                          },
                        ),

                        SizedBox(height: isSmallHeight ? 10 : 20),

                        // Sign up
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 5,
                          children: [
                            const Text(
                              "ليس لديك حساب؟",
                              style: AppTextStyles.bodySecondary,
                            ),
                            InkWell(
                              onTap: () =>
                                  Get.to(() => const AccountTypeScreen()),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 4,
                                ),
                                child: Text(
                                  'إنشاء حساب',
                                  style: AppTextStyles.body,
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
            ),
          ),
        ],
      ),
    );
  }

  // Remember me checkbox
  Widget _rememberMeCheckbox() {
    return InkWell(
      onTap: () => setState(() => _remember = !_remember),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            fillColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                  ? AppColors.tealMid
                  : AppColors.accentSoft,
            ),
            value: _remember,
            onChanged: (value) => setState(() => _remember = value ?? false),
          ),
          const Flexible(
            child: Text(
              'تذكرني',
              style: AppTextStyles.bodySecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Forgot password
  Widget _forgotPassword() {
    return InkWell(
      onTap: () => Get.to(() => const ForgotPasswordScreen()),
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Text(
          'نسيت كلمة المرور؟',
          style: AppTextStyles.body,
        ),
      ),
    );
  }
}
