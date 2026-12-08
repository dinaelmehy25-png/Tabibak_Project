import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/storage/hive_service.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validator_extension.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/auth_custom_text_field.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/social_buttons_row.dart';
import '../models/login_request.dart';
import '../cubits/login_logic/login_cubit.dart';
import '../cubits/login_logic/login_state.dart';
import 'account_type_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _remember = false;

  // مفيش تحقق قبل أول ضغطة على «تسجيل الدخول»؛ بعدها بيتحقق مع الكتابة
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  // اللغة المختارة («ar» / «en»): بتتحفظ في Hive زي تفضيل البروفايل
  static const _languageKey = 'app_language';
  String _language = 'ar';

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // آخر لغة اختارها المستخدم على الجهاز (الافتراضي عربي زي بداية التطبيق)
    _language =
        (HiveService.box(HiveService.session).get(_languageKey) as String?) ??
            'ar';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // تسجيل الدخول العادي
  void _login() {
    // أول ضغطة بتشغّل التحقق، وبعدها بيفضل شغال مع الكتابة
    if (_autovalidateMode != AutovalidateMode.onUserInteraction) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    }

    if (!_formKey.currentState!.validate()) return;
    if (!_rememberRequired()) return;

    FocusScope.of(context).unfocus();

    context.read<LoginCubit>().login(
      LoginRequest(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        remember: _remember,
      ),
    );
  }

  // تسجيل الدخول باستخدام Google
  void _googleLogin() {
    if (!_rememberRequired()) return;
    context.read<LoginCubit>().loginWithGoogle(remember: _remember);
  }

  // تسجيل الدخول باستخدام Facebook
  void _facebookLogin() {
    if (!_rememberRequired()) return;
    context.read<LoginCubit>().loginWithFacebook(remember: _remember);
  }

  // «تذكرني» إجبارية: مفيش دخول من غيرها (إيميل أو جوجل أو فيسبوك)
  bool _rememberRequired() {
    if (_remember) return true;
    AppToast.show(context, 'لازم تعلّم على «تذكرني» الأول عشان تقدر تدخل');
    return false;
  }

  // زرار اللغة (كورة العالم): بيبدّل عربي/English ويحفظ الاختيار في Hive.
  // تبديل نصوص الواجهة نفسه لسه محتاج ملف الترجمة — الاختيار محفوظ للأساس.
  Widget _languageButton() {
    final isArabic = _language == 'ar';
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () async {
        final next = isArabic ? 'en' : 'ar';
        setState(() => _language = next);
        await HiveService.box(HiveService.session).put(_languageKey, next);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.55)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, size: 16, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(
              isArabic ? 'عربي' : 'English',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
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
                    autovalidateMode: _autovalidateMode,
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
                        BlocConsumer<LoginCubit, LoginState>(
                          listenWhen: (_, __) => route?.isCurrent ?? false,
                          listener: (context, state) {
                            if (state is LoginFailure) {
                              AppToast.show(context, state.message);
                            } else if (state is LoginPendingApproval) {
                              AppToast.show(context, 'لا يزال حسابك قيد المراجعة');
                            } else if (state is LoginSuccess) {
                              Get.offAll(() => state.user.role.homeScreen);
                            }
                          },
                          builder: (context, state) {
                            final loading = state is LoginLoading;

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
                        BlocBuilder<LoginCubit, LoginState>(
                          builder: (context, state) {
                            final loading = state is LoginLoading;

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

          // زرار اللغة فوق في الركن، بره المحتوى اللي بيتسكرول
          PositionedDirectional(
            top: 0,
            end: 8,
            child: SafeArea(
              minimum: const EdgeInsets.all(8),
              child: _languageButton(),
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
