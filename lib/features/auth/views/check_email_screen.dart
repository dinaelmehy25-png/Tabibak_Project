import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/custom_button.dart';
import '../cubits/password_logic/password_cubit.dart';
import '../cubits/password_logic/password_state.dart';

class CheckEmailScreen extends StatefulWidget {
  const CheckEmailScreen({
    super.key,
    required this.email,
  });

  final String email;

  @override
  State<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends State<CheckEmailScreen> {
  static const _cooldown = 60;

  int _seconds = _cooldown;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();

    if (mounted) setState(() => _seconds = _cooldown);

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_seconds <= 1) {
          timer.cancel();
          setState(() => _seconds = 0);
        } else {
          setState(() => _seconds--);
        }
      },
    );
  }

  void _resend() {
    final cubit = context.read<PasswordCubit>();

    // نتجاهل الضغط المتكرر أثناء الإرسال
    if (cubit.state is PasswordLoading) return;

    // التايمر هيبدأ لما الإرسال ينجح (في الـ listener)
    cubit.forgotPassword(widget.email);
  }

  void _backToLogin() {
    Get.until((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);

    final isSmallWidth = MediaQuery.of(context).size.width < 360;

    final horizontalPadding = isSmallWidth ? 20.0 : 32.0;
    final canResend = _seconds <= 0;

    return BlocListener<PasswordCubit, PasswordState>(
      listenWhen: (_, __) => route?.isCurrent ?? false,
      listener: (context, state) {
        if (state is PasswordResetEmailSent) {
          _startTimer();

          AppToast.show(context, 'تم إرسال الرابط مرة أخرى');
        } else if (state is PasswordFailure) {
          AppToast.show(context, state.message);
        }
      },
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            child: Column(
              children: [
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
                          border: Border.all(
                            color: AppColors.primary,
                          ),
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

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 8,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 420,
                        ),
                        child: Column(
                          spacing: 16,
                          children: [
                            Image.asset(
                              AppAssets.logo,
                              height: 120,
                              fit: BoxFit.contain,
                            ),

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
                                Icons.mark_email_read_outlined,
                                size: 32,
                                color: AppColors.secondary,
                              ),
                            ),

                            Text(
                              'تحقق من بريدك الإلكتروني',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.h1.copyWith(
                                color: AppColors.primary,
                              ),
                            ),

                            Text(
                              'أرسلنا رابط إعادة تعيين كلمة المرور إلى\n'
                                  '${widget.email}',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodySecondary,
                            ),

                            const Text(
                              'افتح الرابط، وأدخل كلمة المرور الجديدة، '
                                  'ثم عد وسجّل الدخول.\n'
                                  'وتحقق أيضًا من مجلد الرسائل غير المرغوب فيها.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    8,
                    horizontalPadding,
                    20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 420,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 16,
                        children: [
                          CustomButton(
                            label: canResend
                                ? 'إعادة إرسال الرابط'
                                : 'إعادة الإرسال بعد $_seconds ث',
                            onPressed: canResend ? _resend : null,
                          ),

                          GestureDetector(
                            onTap: _backToLogin,
                            child: Text(
                              'العودة إلى تسجيل الدخول',
                              style: AppTextStyles.bodySecondary.copyWith(
                                color: AppColors.primary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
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
