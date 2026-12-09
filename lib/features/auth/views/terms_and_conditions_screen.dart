import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../l10n/app_localizations.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  static List<_TermItem> _terms(AppLocalizations l) => [
    _TermItem(
      icon: Icons.person_outline_rounded,
      title: l.terms1Title,
      description:
      l.terms1Body,
    ),
    _TermItem(
      icon: Icons.verified_user_outlined,
      title: l.terms2Title,
      description:
      l.terms2Body,
    ),
    _TermItem(
      icon: Icons.medical_services_outlined,
      title: l.terms3Title,
      description:
      l.terms3Body,
    ),
    _TermItem(
      icon: Icons.local_hospital_outlined,
      title: l.terms4Title,
      description:
      l.terms4Body,
    ),
    _TermItem(
      icon: Icons.fact_check_outlined,
      title: l.terms5Title,
      description:
      l.terms5Body,
    ),
    _TermItem(
      icon: Icons.block_outlined,
      title: l.terms6Title,
      description:
      l.terms6Body,
    ),
    _TermItem(
      icon: Icons.update_rounded,
      title: l.terms7Title,
      description:
      l.terms7Body,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopBar(title: AppLocalizations.of(context)!.termsAndConditions),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(context),

                    const SizedBox(height: 22),

                    _introCard(context),

                    const SizedBox(height: 26),

                    Text(
                      AppLocalizations.of(context)!.termsReadCarefully,
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      AppLocalizations.of(context)!.termsIntro,
                      style: AppTextStyles.bodySecondary,
                    ),

                    const SizedBox(height: 18),

                    ..._terms(AppLocalizations.of(context)!).map(
                          (term) => _termCard(term),
                    ),

                    const SizedBox(height: 12),

                    _agreementInfo(context),
                  ],
                ),
              ),
            ),

            _bottomButton(context),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.tealMid,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: Colors.white,
              size: 36,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            AppLocalizations.of(context)!.termsAndConditions,
            textAlign: TextAlign.center,
            style: AppTextStyles.h2.copyWith(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            AppLocalizations.of(context)!.termsGuide,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _introCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 25,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              AppLocalizations.of(context)!.termsWelcome,
              style: AppTextStyles.bodySecondary.copyWith(
                height: 1.6,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _termCard(_TermItem term) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divider,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              term.icon,
              color: AppColors.primary,
              size: 23,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  term.title,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  term.description,
                  style: AppTextStyles.bodySecondary.copyWith(
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _agreementInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.termsAcknowledge,
              style: AppTextStyles.bodySecondary.copyWith(
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomButton(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(
            color: AppColors.divider,
          ),
        ),
      ),
      child: SizedBox(
        height: 50,
        child: ElevatedButton(
          onPressed: () => Get.back(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            AppLocalizations.of(context)!.backToSignup,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _TermItem {
  final IconData icon;
  final String title;
  final String description;

  const _TermItem({
    required this.icon,
    required this.title,
    required this.description,
  });
}
