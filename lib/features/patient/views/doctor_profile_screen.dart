import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:tabibak/features/patient/models/booking_%20result_model_demo/booking_doctor.dart';
import '../cubit/doctor_profile_logic/doctor_profile_state.dart'
    show DoctorProfileState, DoctorProfileStatus;

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_toast.dart';
import '../models/doctor_model.dart';
import '../cubit/doctor_profile_logic/doctor_profile_cubit.dart';
import 'patient_navigation.dart';

class DoctorProfileScreen extends StatelessWidget {
  const DoctorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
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
                    state.message ?? 'حدث خطأ',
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
                isFavorite: state.isFavorite,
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
  final bool isFavorite;

  const _Content({
    required this.profile,
    required this.tab,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TopBar(doctorId: profile.id, isFavorite: isFavorite),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _ProfileCard(profile: profile),
              const SizedBox(height: 16),
              _StatsGrid(profile: profile),
              const SizedBox(height: 16),
              _Tabs(
                  selected: tab,
                  reviewsCount: profile.reviewsCount,
                  showCount: profile.hasVerifiedStats),
              const SizedBox(height: 16),
              if (tab == 0) _AboutTab(profile: profile),
              if (tab == 1) _ClinicTab(profile: profile),
              if (tab == 2) _ReviewsTab(profile: profile),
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

class _Stars extends StatelessWidget {
  final int rating;
  final double size;

  const _Stars({required this.rating, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(
          Icons.star,
          size: size,
          color: i < rating ? AppColors.primary : AppColors.primarySoft,
        ),
      ),
    );
  }
}

// ───────────────────────── Top bar ─────────────────────────

class _TopBar extends StatelessWidget {
  final String doctorId;
  final bool isFavorite;

  const _TopBar({required this.doctorId, required this.isFavorite});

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
          const Expanded(
            child: Text(
              'الملف الشخصي للطبيب',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTextStyles.fontAr,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          // Bookmark = add / remove from favourites (saved in Hive).
          _CircleIcon(
            icon: isFavorite ? Icons.bookmark : Icons.bookmark_border,
            onTap: () {
              context.read<DoctorProfileCubit>().toggleFavorite();
              AppToast.show(
                context,
                isFavorite ? 'أُزيل من المفضلة' : 'أُضيف إلى المفضلة',
              );
            },
          ),
          const SizedBox(width: 8),
          // Copies the doctor's link (like the design).
          // TODO(backend): use the real doctor page link when it exists.
          _CircleIcon(
            icon: Icons.ios_share,
            onTap: () async {
              await Clipboard.setData(
                  ClipboardData(text: 'https://tabibak.app/doctors/$doctorId'));
              if (context.mounted) {
                AppToast.show(context, 'تم نسخ رابط الطبيب');
              }
            },
          ),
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
            profile.specialty,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppTextStyles.fontAr,
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: AppColors.primary, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${profile.rating}',
                      style: const TextStyle(
                        fontFamily: AppTextStyles.fontAr,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${profile.reviewsCount} تقييم)',
                      style: const TextStyle(
                        fontFamily: AppTextStyles.fontAr,
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => context.read<DoctorProfileCubit>().changeTab(2),
                child: const Text(
                  'عرض التقييمات ➔',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontAr,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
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
                label: 'سعر الكشف',
                value: '${profile.price} ج.م',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                emoji: '⏱️',
                label: 'مدة الانتظار',
                value: '~${profile.waitMinutes} دقيقة',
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
                  label: 'الخبرة',
                  value: '+${profile.experienceYears} سنة',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  emoji: '👥',
                  label: 'المرضى',
                  value: '+${profile.patientsCount} مريض',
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
  final int reviewsCount;

  /// عدد التقييمات بيظهر في اسم التبويب بس لما يكون عدد موثوق (ديمو).
  final bool showCount;

  const _Tabs(
      {required this.selected,
      required this.reviewsCount,
      this.showCount = true});

  @override
  Widget build(BuildContext context) {
    final titles = [
      'عن الطبيب',
      'العنوان والعيادة',
      showCount ? 'التقييمات ($reviewsCount)' : 'التقييمات'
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
              const _SectionTitle('نبذة عن الطبيب'),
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
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('الخدمات المقدمة'),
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
              const _SectionTitle('عنوان العيادة'),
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
              const _SectionTitle('مواعيد العمل'),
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

// ───────────────────────── Tab 2: Reviews ─────────────────────────

class _ReviewsTab extends StatelessWidget {
  final DoctorProfileModel profile;

  const _ReviewsTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    // الدكتور المنشور (الحقيقي): مفيش تقييمات وهمية — حالة فاضية صادقة
    if (!profile.hasVerifiedStats) {
      return const _Card(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: Text(
              'لا توجد تقييمات معروضة لهذا الطبيب بعد',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTextStyles.fontAr,
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }
    return Column(
      children: [
        _Card(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [5, 4, 3, 2, 1].map((star) {
                    final percent = profile.ratingPercents[star] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 32,
                            child: Text(
                              '$percent%',
                              style: const TextStyle(
                                fontFamily: AppTextStyles.fontAr,
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: percent / 100,
                                minHeight: 8,
                                color: AppColors.primary,
                                backgroundColor: AppColors.offBackground,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.star,
                              size: 14, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            '$star',
                            style: const TextStyle(
                              fontFamily: AppTextStyles.fontAr,
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                children: [
                  Text(
                    '${profile.rating}',
                    style: const TextStyle(
                      fontFamily: AppTextStyles.fontAr,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  _Stars(rating: profile.rating.round(), size: 18),
                  const SizedBox(height: 4),
                  Text(
                    '${profile.reviewsCount} تقييم',
                    style: const TextStyle(
                      fontFamily: AppTextStyles.fontAr,
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...profile.reviews.map(
          (review) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ReviewCard(review: review),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary,
                child: Text(
                  review.name.characters.first,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontAr,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.name,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.fontAr,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    _Stars(rating: review.rating, size: 14),
                  ],
                ),
              ),
              Text(
                review.timeAgo,
                style: const TextStyle(
                  fontFamily: AppTextStyles.fontAr,
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.comment,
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
              const Text(
                'سعر الكشف',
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
                    '${profile.price} ج.م',
                    style: const TextStyle(
                      fontFamily: AppTextStyles.fontAr,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const Text(
                    ' / كشف',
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
                child: const Text(
                  '📅 احجز كشف الآن',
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
