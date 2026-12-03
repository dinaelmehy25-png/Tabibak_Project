import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tabibak/features/auth/views/register_screen.dart';

import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/account_type_card.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/custom_button.dart';

enum AccountType { patient, doctor, assistant }

class AccountTypeScreen extends StatefulWidget {
  const AccountTypeScreen({super.key});

  @override
  State<AccountTypeScreen> createState() =>
      _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen> {
  AccountType? _selected;

  void _onNext() {
    if (_selected == null) {
      AppToast.show(context, 'يُرجى اختيار نوع الحساب أولًا');
      return;
    }

    Get.to(() => RegisterScreen(role: _selected!));
  }

  @override
  Widget build(BuildContext context) {
    // Media Query
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    final isSmallWidth = screenWidth < 360;
    final isSmallHeight = screenHeight < 700;

    final horizontalPadding = isSmallWidth ? 16.0 : 20.0;
    final verticalPadding = isSmallHeight ? 16.0 : 24.0;
    final itemSpacing = isSmallHeight ? 14.0 : 20.0;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 600,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: itemSpacing,
                  children: [
                    // Title
                    Text(
                      "كيف ستستخدم طبيبك؟",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(
                        fontSize: isSmallWidth ? 24 : null,
                      ),
                    ),

                    // Subtitle
                    Text(
                      "اختر نوع حسابك للبدء.",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySecondary,
                    ),

                    // Patient
                    AccountTypeCard(
                      title: "مريض",
                      description:
                      "أدِر سجلّك الصحي، واحجز المواعيد، وتواصل مع فريقك الطبي.",
                      icon: Icons.group,
                      isSelected: _selected == AccountType.patient,
                      onTap: () {
                        setState(() {
                          _selected = AccountType.patient;
                        });
                      },
                    ),

                    // Doctor
                    AccountTypeCard(
                      title: "طبيب",
                      description:
                      "اطّلع على ملفات المرضى، وأدِر المواعيد، ونسّق الرعاية داخل الشبكة.",
                      icon: Icons.local_hospital_outlined,
                      isSelected: _selected == AccountType.doctor,
                      onTap: () {
                        setState(() {
                          _selected = AccountType.doctor;
                        });
                      },
                    ),

                    // Assistant
                    AccountTypeCard(
                      title: "مساعد",
                      description:
                      "أدِر قائمة انتظار العيادة، واستقبل الحجوزات المباشرة، ونظّم جدول الطبيب اليومي.",
                      icon: Icons.assignment_ind_outlined,
                      isSelected: _selected == AccountType.assistant,
                      onTap: () {
                        setState(() {
                          _selected = AccountType.assistant;
                        });
                      },
                    ),

                    // Next button
                    CustomButton(
                      label: 'التالي',
                      onPressed: _onNext,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
