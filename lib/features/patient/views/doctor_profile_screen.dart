import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:tabibak/features/patient/models/booking_%20result_model_demo/booking_doctor.dart';
import '../cubit/doctor_profile_logic/doctor_profile_state.dart'
    show DoctorProfileState, DoctorProfileStatus;

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../models/doctor_model.dart';
import '../cubit/doctor_profile_logic/doctor_profile_cubit.dart';
import 'patient_navigation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

class DoctorProfileScreen extends StatelessWidget {
  const DoctorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocBuilder<DoctorProfileCubit, DoctorProfileState>(
            builder: (context, state) {
              if (state.status == DoctorProfileStatus.loading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (state.status == DoctorProfileStatus.error ||
                  state.profile == null) {
                return Center(
                  child: Text(
                    state.message ??
                        AppLocalizations.of(context)!.anErrorOccurred,
                    style: const TextStyle(
                      fontFamily: AppTextStyles.fontAr,
                      color: AppColors.error,
                    ),
                  ),
                );
              }
              return _Content(
                profile: state.profile!,
                tab: state.tabIndex,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final DoctorProfileModel profile;
  final int tab;

  const _Content({
    required this.profile,
    required this.tab,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _TopBar(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _ProfileCard(profile: profile),
              const SizedBox(height: 16),
              _StatsGrid(profile: profile),
              const SizedBox(height: 16),
              _Tabs(selected: tab),
              const SizedBox(height: 16),
              if (tab == 0) _AboutTab(profile: profile),
              if (tab == 1) _ClinicTab(profile: profile),
            ],
          ),
        ),
        _BookBar(profile: profile),
      ],
    );
  }
}

// ───────────────────────── Shared bits ─────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: child,
    );
  }
}

class _CircleIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _CircleIcon({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary),
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
    );
  }
}

// ───────────────────────── Top bar ─────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          _CircleIcon(
            icon: Icons.arrow_forward,
            onTap: () => Get.back(),
          ),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.doctorProfile,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTextStyles.fontAr,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          // مكان فاضي بعرض زرار الرجوع عشان العنوان يفضل في النص
          // (زراري المفضلة والمشاركة اتشالوا).
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}

// ───────────────────────── Profile card ─────────────────────────

class _ProfileCard extends StatelessWidget {
  final DoctorProfileModel profile;

  const _ProfileCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        children: [
          SizedBox(
            width: 140,
            height: 140,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primarySoft,
                    border: Border.all(color: AppColors.primary),
                    image: profile.photoBytes == null
                        ? null
                        : DecorationImage(
                            image: MemoryImage(profile.photoBytes!),
                            fit: BoxFit.cover,
                          ),
                  ),
                  child: profile.photoBytes == null
                      ? const Text('🧑‍⚕️', style: TextStyle(fontSize: 64))
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child:
                        const Icon(Icons.check, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            profile.name,
            style: const TextStyle(
              fontFamily: AppTextStyles.fontAr,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            LocaleCubit.dv(profile.specialty),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppTextStyles.fontAr,
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Stats ─────────────────────────

class _StatsGrid extends StatelessWidget {
  final DoctorProfileModel profile;

  const _StatsGrid({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                emoji: '💰',
                label: AppLocalizations.of(context)!.consultationFee,
                value: AppLocalizations.of(context)!.egp(profile.price),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                emoji: '⏱️',
                // الحضور قبل الموعد (مش مدة انتظار)
                label: AppLocalizations.of(context)!.arriveBeforeTheAppointment,
                value: AppLocalizations.of(context)!.s15Minutes,
              ),
            ),
          ],
        ),
        // أرقام الخبرة والمرضى بتتعرض بس لما تكون موثوقة (وضع الديمو).
        // للدكتور المنشور (الحقيقي) مفيش أرقام وهمية على بروفايله.
        if (profile.hasVerifiedStats) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  emoji: '🧑‍⚕️',
                  label: AppLocalizations.of(context)!.experience,
                  value: AppLocalizations.of(context)!
                      .years(profile.experienceYears),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  emoji: '👥',
                  label: AppLocalizations.of(context)!.patients,
                  value: AppLocalizations.of(context)!
                      .patients2(profile.patientsCount),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;

  const _StatCard({
    required this.emoji,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontAr,
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontAr,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Tabs ─────────────────────────

class _Tabs extends StatelessWidget {
  final int selected;

  const _Tabs({required this.selected});

  @override
  Widget build(BuildContext context) {
    final titles = [
      AppLocalizations.of(context)!.aboutTheDoctor,
      AppLocalizations.of(context)!.addressAndClinic,
    ];
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        children: List.generate(titles.length, (i) {
          final isSelected = i == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => context.read<DoctorProfileCubit>().changeTab(i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  titles[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontAr,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ───────────────────────── Tab 0: About ─────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: AppTextStyles.fontAr,
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  final DoctorProfileModel profile;

  const _AboutTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(AppLocalizations.of(context)!.doctorBio),
              Text(
                profile.bio,
                style: const TextStyle(
                  fontFamily: AppTextStyles.fontAr,
                  fontSize: 14,
                  height: 1.8,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (profile.services.isNotEmpty)
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(AppLocalizations.of(context)!.servicesOffered),
                ...profile.services.map(
                  (service) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primarySoft,
                            border: Border.all(color: AppColors.badgeBorder),
                          ),
                          child: const Icon(Icons.check,
                              size: 16, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            service,
                            style: const TextStyle(
                              fontFamily: AppTextStyles.fontAr,
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── Tab 1: Clinic ─────────────────────────

class _ClinicTab extends StatelessWidget {
  final DoctorProfileModel profile;

  const _ClinicTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(AppLocalizations.of(context)!.clinicAddress),
              Text(
                '📍 ${profile.address}',
                style: const TextStyle(
                  fontFamily: AppTextStyles.fontAr,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(AppLocalizations.of(context)!.workingHours),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${profile.workingHours} 🕒',
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontAr,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Bottom booking bar ─────────────────────────

class _BookBar extends StatelessWidget {
  final DoctorProfileModel profile;

  const _BookBar({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.consultationFee,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontAr,
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    AppLocalizations.of(context)!.egp(profile.price),
                    style: const TextStyle(
                      fontFamily: AppTextStyles.fontAr,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context)!.visit,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontAr,
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => PatientNavigation.openBooking(
                    BookingDoctor.fromProfile(profile)),
                child: Text(
                  AppLocalizations.of(context)!.bookAVisitNow,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontAr,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
