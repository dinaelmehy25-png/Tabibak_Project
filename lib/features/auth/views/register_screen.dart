import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/services/file_picker_service.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validator_extension.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/auth_custom_text_field.dart';
import '../../../core/widgets/social_buttons_row.dart';
import '../models/register_request.dart';
import '../cubits/register_logic/register_cubit.dart';
import '../cubits/register_logic/register_state.dart';
import 'account_type_screen.dart';
import 'terms_and_conditions_screen.dart';
import '../../../l10n/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.role});

  final AccountType role;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = FilePickerService();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _licenseController = TextEditingController();
  final _experienceController = TextEditingController();

  late final RegisterCubit _cubit;

  String? _gender;
  String? _specialty;
  String? _degree;
  File? _card;

  bool _agreed = false;
  bool _showTermsError = false;
  bool _showCardError = false;

  // هل التسجيل باستخدام Google؟
  bool _isGoogleSignUp = false;

  // التسجيل خلص (نجاح أو قيد المراجعة)، فمنمسحش حساب Google
  bool _completed = false;

  // عملية تسجيل شغالة (سوشيال أو إرسال النموذج): منع الضغط المتكرر
  bool _busy = false;

  // مفيش تحقق قبل أول ضغطة على «إنشاء حساب»؛ بعدها بيتحقق مع الكتابة
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  // بيحدّث _busy، وبيعيد بناء الشاشة عشان PopScope يتحدّث. لو الشاشة اتقفلت
  // بالفعل بيغيّر القيمة بس من غير setState.
  void _setBusy(bool value) {
    if (_busy == value) return;
    if (mounted) {
      setState(() => _busy = value);
    } else {
      _busy = value;
    }
  }

  static const _specialties = [
    'Cardiology',
    'Internal Medicine',
    'Orthopedics',
    'Pediatrics',
    'Dentistry',
    'Ophthalmology',
    'Neurology',
    'Obstetrics & Gynecology',
    'Dermatology',
  ];

  static const _degrees = [
    'Consultant',
    'Specialist',
    'Resident',
    'General Practitioner',
  ];

  bool get _isAssistant => widget.role == AccountType.assistant;
  bool get _isDoctor => widget.role == AccountType.doctor;

  UserRole get _userRole => switch (widget.role) {
    AccountType.patient => UserRole.patient,
    AccountType.doctor => UserRole.doctor,
    AccountType.assistant => UserRole.assistant,
  };

  @override
  void initState() {
    super.initState();
    // نحفظ الـ cubit هنا لأن context.read مينفعش في dispose
    _cubit = context.read<RegisterCubit>();
  }

  @override
  void dispose() {
    // خرج من الشاشة قبل ما يكمل تسجيل Google: امسحي الحساب الناقص
    if (_isGoogleSignUp && !_completed) {
      _cubit.cancelGoogleRegistration();
    }

    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _licenseController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  // ---------------- Google Registration ----------------

  Future<void> _googleRegister() async {
    if (_busy) return;
    _setBusy(true);

    try {
      final user = await context
          .read<RegisterCubit>()
          .startGoogleRegistration();

      if (user == null) return;

      if (!mounted) {
        // رجع من الشاشة وهو لسه بيكمّل تسجيل جوجل: امسحي الحساب الناقص ده
        // بس. الشرط بيتأكد إن الجلسة الحالية هي نفس الحساب اللي اتعمل هنا،
        // عشان منمسحش جلسة أحدث مختلفة لو المستخدم بدأ تسجيل تاني بسرعة.
        if (FirebaseAuth.instance.currentUser?.uid == user.uid) {
          try {
            await _cubit.cancelGoogleRegistration();
          } catch (_) {}
        }
        return;
      }

      setState(() {
        _isGoogleSignUp = true;

        _nameController.text = user.displayName ?? '';
        _emailController.text = user.email ?? '';
      });
    } finally {
      _setBusy(false);
    }
  }

  // ---------------- Facebook Registration ----------------

  Future<void> _facebookRegister() async {
    if (_busy) return;
    _setBusy(true);

    try {
      final user = await context
          .read<RegisterCubit>()
          .startFacebookRegistration();

      if (user == null) return;

      if (!mounted) {
        // نفس منطق جوجل: امسحي الحساب الناقص ده بس، وجلسة أحدث متتمسحش
        if (FirebaseAuth.instance.currentUser?.uid == user.uid) {
          try {
            await _cubit.cancelGoogleRegistration();
          } catch (_) {}
        }
        return;
      }

      // فيسبوك أحياناً بيسيب user.email فاضي وبيحط الإيميل في providerData
      final providerEmail = user.providerData
          .map((p) => p.email)
          .whereType<String>()
          .firstWhere((e) => e.trim().isNotEmpty, orElse: () => '');

      var fbEmail = user.email ?? providerEmail;
      if (fbEmail.isEmpty) {
        fbEmail = await _cubit.facebookGraphEmail() ?? '';
        if (!mounted) return;
      }

      setState(() {
        _isGoogleSignUp = true;

        _nameController.text = user.displayName ?? '';
        _emailController.text = fbEmail;
      });
    } finally {
      _setBusy(false);
    }
  }

  // ---------------- Submit Registration ----------------

  Future<void> _submit() async {
    if (_busy) return;

    // أول ضغطة بتشغّل التحقق، وبعدها بيفضل شغال مع الكتابة
    if (_autovalidateMode != AutovalidateMode.onUserInteraction) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    }

    final formOk = _formKey.currentState!.validate();
    final cardOk = !_isDoctor || _card != null;

    setState(() {
      _showTermsError = !_agreed;
      _showCardError = !cardOk;
    });

    if (!formOk || !_agreed || !cardOk) return;

    _setBusy(true);

    final request = RegisterRequest(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),

      // Google لا يحتاج كلمة مرور
      password: _isGoogleSignUp
          ? ''
          : _passwordController.text,

      age: int.parse(_ageController.text.trim()),
      gender: _gender!,
      role: _userRole,

      specialty: _isDoctor ? _specialty : null,
      degree: _isDoctor ? _degree : null,

      licenseNumber: _isDoctor
          ? _licenseController.text.trim()
          : null,

      yearsOfExperience: _isDoctor
          ? int.parse(_experienceController.text.trim())
          : null,

      syndicateCard: _isDoctor ? _card : null,
    );

    // تحديد طريقة التسجيل
    try {
      if (_isGoogleSignUp) {
        await context.read<RegisterCubit>().registerWithGoogle(request);
      } else {
        await context.read<RegisterCubit>().register(request);
      }
    } finally {
      _setBusy(false);
    }
  }

  // ---------------- Pick Doctor Card ----------------

  Future<void> _pickCard() async {
    final result = await _picker.pickDocument();

    if (!mounted) return;

    if (result.error != null) {
      AppToast.show(context, result.error!);
      return;
    }

    if (!result.ok) return;

    setState(() {
      _card = result.file;
      _showCardError = false;
    });
  }

  // ---------------- Pending Approval Dialog ----------------

  void _showPendingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.requestSentTitle),
        content: Text(
          AppLocalizations.of(context)!.requestSentBody,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Get.until((r) => r.isFirst);
            },
            child: Text(AppLocalizations.of(context)!.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);

    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    final isSmallWidth = screenWidth < 360;
    final isSmallHeight = screenHeight < 750;

    final horizontalPadding = isSmallWidth ? 16.0 : 30.0;
    final verticalPadding = isSmallHeight ? 12.0 : 20.0;
    final itemSpacing = isSmallHeight ? 12.0 : 16.0;
    final logoWidth = isSmallWidth ? 105.0 : 132.0;

    // أثناء التسجيل (تسجيل سوشيال أو إرسال) الرجوع بيتمنع، وعادي لما الشاشة فاضية
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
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
                          width: logoWidth,
                          fit: BoxFit.contain,
                        ),

                        // Username
                        AuthTextField(
                          label: AppLocalizations.of(context)!.username,
                          hintText: AppLocalizations.of(context)!.usernameHint,
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          validator: (v) => v.validateRequired,
                        ),

                        // Email
                        AuthTextField(
                          label: AppLocalizations.of(context)!.email,
                          hintText: AppLocalizations.of(context)!.emailHint,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          textDirection: TextDirection.ltr,
                          validator: (v) =>
                          v.validateRequired ?? v.validateEmail,
                        ),

                        // Age
                        AuthTextField(
                          label: AppLocalizations.of(context)!.age,
                          hintText: AppLocalizations.of(context)!.ageHint,
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          maxLength: 3,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (v) =>
                              v.validateIntBetween(18, 100, AppLocalizations.of(context)!.ageInvalid),
                        ),

                        // Gender
                        _selectField(
                          label: AppLocalizations.of(context)!.gender,
                          hint: AppLocalizations.of(context)!.genderHint,
                          items: const ['Male', 'Female'],
                          value: _gender,
                          onSelected: (v) => setState(() => _gender = v),
                          errorMessage: AppLocalizations.of(context)!.genderRequired,
                        ),

                        // Doctor only
                        if (_isDoctor) ..._doctorFields(),

                        // Password fields: normal registration only
                        if (!_isGoogleSignUp) ...[
                          AuthTextField(
                            label: AppLocalizations.of(context)!.password,
                            hintText: AppLocalizations.of(context)!.passwordHint,
                            controller: _passwordController,
                            isPassword: true,
                            textInputAction: TextInputAction.next,
                            validator: (v) => v.validatePassword(),
                          ),

                          // Confirm password
                          AuthTextField(
                            label: AppLocalizations.of(context)!.confirmPassword,
                            hintText: AppLocalizations.of(context)!.confirmPasswordHint,
                            controller: _confirmController,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            validator: (v) {
                              if (v.validateRequired != null) {
                                return v.validateRequired;
                              }

                              return v.validateMatches(
                                _passwordController.text,
                                AppLocalizations.of(context)!.passwordsMismatch,
                              );
                            },
                          ),
                        ],

                        // Assistant only: التسجيل بالدعوة
                        if (_isAssistant)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              AppLocalizations.of(context)!.assistantInviteOnly,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),

                        // Terms
                        _termsRow(),

                        // Sign up button
                        BlocConsumer<RegisterCubit, RegisterState>(
                          listenWhen: (_, __) =>
                          route?.isCurrent ?? false,
                          listener: (context, state) {
                            if (state is RegisterFailure) {
                              AppToast.show(context, state.message);
                            } else if (state is RegisterPendingApproval) {
                              _completed = true;
                              _showPendingDialog();
                            } else if (state is RegisterSuccess) {
                              _completed = true;
                              Get.offAll(() => state.user.role.homeScreen);
                            }
                          },
                          builder: (context, state) {
                            final loading = state is RegisterLoading;

                            return CustomButton(
                              label: AppLocalizations.of(context)!.createAccount,
                              isLoading: loading,
                              onPressed: _submit,
                            );
                          },
                        ),

                        // Social login title
                        Text(
                          AppLocalizations.of(context)!.orContinueWith,
                          style: AppTextStyles.bodySecondary,
                        ),

                        // Social buttons
                        BlocBuilder<RegisterCubit, RegisterState>(
                          builder: (context, state) {
                            final loading = state is RegisterLoading;

                            return SocialButtonsRow(
                              onGoogle: loading ? null : _googleRegister,
                              onFacebook: loading ? null : _facebookRegister,
                            );
                          },
                        ),

                        // Login link
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 5,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.haveAccount,
                              style: AppTextStyles.bodySecondary,
                            ),
                            GestureDetector(
                              onTap: _busy
                                  ? null
                                  : () => Get.until((r) => r.isFirst),
                              child: Text(
                                AppLocalizations.of(context)!.login,
                                style: AppTextStyles.body,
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
        ),
      ),
    );
  }

  // ---------------- Doctor fields ----------------

  List<Widget> _doctorFields() {
    return [
      const Divider(color: AppColors.divider),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          AppLocalizations.of(context)!.professionalInfo,
          style: AppTextStyles.h3.copyWith(
            color: AppColors.accent,
          ),
        ),
      ),
      _selectField(
        label: AppLocalizations.of(context)!.specialty,
        hint: AppLocalizations.of(context)!.specialtyHint,
        items: _specialties,
        value: _specialty,
        onSelected: (v) => setState(() => _specialty = v),
        errorMessage: AppLocalizations.of(context)!.specialtyRequired,
      ),
      _selectField(
        label: AppLocalizations.of(context)!.degree,
        hint: AppLocalizations.of(context)!.degreeHint,
        items: _degrees,
        value: _degree,
        onSelected: (v) => setState(() => _degree = v),
        errorMessage: AppLocalizations.of(context)!.degreeRequired,
      ),
      AuthTextField(
        label: AppLocalizations.of(context)!.licenseNumber,
        hintText: AppLocalizations.of(context)!.licenseNumberHint,
        controller: _licenseController,
        textInputAction: TextInputAction.next,
        validator: (v) => v.validateLicenseNumber,
      ),
      AuthTextField(
        label: AppLocalizations.of(context)!.experienceYears,
        hintText: AppLocalizations.of(context)!.experienceYearsHint,
        controller: _experienceController,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        maxLength: 2,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        validator: (v) => v.validateIntBetween(0, 60),
      ),
      _cardUpload(),
      Text(
        AppLocalizations.of(context)!.doctorReviewNote,
        style: AppTextStyles.caption,
      ),
    ];
  }

  // ---------------- Card Upload ----------------

  Widget _cardUpload() {
    final borderColor =
    _showCardError ? AppColors.error : AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.syndicateCard,
          style: AppTextStyles.bodySecondary.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        CustomPaint(
          painter: _DashedRRectPainter(color: borderColor),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _card?.path.split(RegExp(r'[\\/]')).last ??
                        AppLocalizations.of(context)!.noFileSelected,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySecondary.copyWith(
                      fontSize: 13,
                      color: _card == null
                          ? AppColors.textDisabled
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _pickCard,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(70, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(
                      color: AppColors.primary,
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: Text(AppLocalizations.of(context)!.upload),
                ),
              ],
            ),
          ),
        ),
        if (_showCardError)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 6, start: 12),
            child: Text(
              AppLocalizations.of(context)!.syndicateCardRequired,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
      ],
    );
  }

  // ---------------- Select field ----------------

  OutlineInputBorder _border(
      Color color, [
        double width = 1,
      ]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    );
  }

  Widget _selectField({
    required String label,
    required String hint,
    required List<String> items,
    required String? value,
    required ValueChanged<String> onSelected,
    required String errorMessage,
  }) {
    return FormField<String>(
      initialValue: value,
      autovalidateMode: _autovalidateMode,
      validator: (_) => value == null ? errorMessage : null,
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.bodySecondary.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (context, constraints) {
                return PopupMenuButton<String>(
                  offset: const Offset(0, 56),
                  constraints: BoxConstraints.tightFor(
                    width: constraints.maxWidth,
                  ),
                  menuPadding: EdgeInsets.zero,
                  color: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                    side: const BorderSide(
                      color: AppColors.fieldBorder,
                    ),
                  ),
                  onSelected: (v) {
                    onSelected(v);
                    state.didChange(v);
                  },
                  itemBuilder: (_) => items.map((item) {
                    final selected = value == item;

                    return PopupMenuItem<String>(
                      value: item,
                      height: 40,
                      child: Text(
                        item,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 16,
                          color: selected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    );
                  }).toList(),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      errorText: state.errorText,
                      suffixIcon: const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.textSecondary,
                      ),
                      border: _border(AppColors.fieldBorder),
                      enabledBorder: _border(AppColors.fieldBorder),
                      errorBorder: _border(AppColors.error),
                    ),
                    child: Text(
                      value ?? hint,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 16,
                        color: value == null
                            ? AppColors.textDisabled
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // ---------------- Terms ----------------

  Widget _termsRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Checkbox(
              fillColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                    ? AppColors.tealMid
                    : AppColors.accentSoft,
              ),
              value: _agreed,
              onChanged: (value) {
                setState(() {
                  _agreed = value ?? false;
                  _showTermsError = false;
                });
              },
            ),
            Text(
              AppLocalizations.of(context)!.iAgreeTo,
              style: AppTextStyles.bodySecondary,
            ),
            GestureDetector(
              onTap: () => Get.to(() => const TermsAndConditionsScreen()),
              child: Text(
                AppLocalizations.of(context)!.termsAndConditions,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        if (_showTermsError)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: Text(
              AppLocalizations.of(context)!.termsRequired,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
      ],
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;

  _DashedRRectPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 1.2;
    const dashLength = 5.0;
    const gapLength = 4.0;

    final paint = Paint()
      ..color = color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          rect,
          const Radius.circular(12),
        ),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;

      while (distance < metric.length) {
        final end = (distance + dashLength)
            .clamp(0.0, metric.length)
            .toDouble();

        canvas.drawPath(
          metric.extractPath(distance, end),
          paint,
        );

        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}