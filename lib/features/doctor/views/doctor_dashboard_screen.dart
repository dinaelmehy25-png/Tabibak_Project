import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../notifications/views/doctor_notifications_screen.dart';
import '../cubit/doctor_dashboard_logic/doctor_dashboard_cubit.dart';
import 'consultation_screen.dart';
import 'manage_assistants_screen.dart';
import 'manage_schedule_screen.dart';
import 'pharmacy_catalog_screen.dart';
import 'doctor_navigation.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  bool _clinicOpen = true;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DoctorDashboardCubit()..load(),
      child: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: const DoctorBottomNav(currentIndex: 0),
        body: SafeArea(
          child: AppBackground(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                  sliver: SliverToBoxAdapter(child: _DashboardHeader(
                    clinicOpen: _clinicOpen,
                    onClinicStatusChanged: _setClinicStatus,
                    onNotificationsTap: () => _open(const DoctorNotificationsScreen()),
                  )),
                ),
                SliverToBoxAdapter(
                  child: _DashboardSection(
                    title: 'نظرة سريعة على اليوم',
                    child: SizedBox(
                      height: 168,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: const [
                          _MetricCard(
                            icon: Icons.groups_rounded,
                            label: 'حالات اليوم',
                            value: '15',
                            unit: 'حالة',
                            footnote: '8 تم الكشف • 7 في الانتظار',
                            progress: 8 / 15,
                          ),
                          _MetricCard(
                            icon: Icons.timer_outlined,
                            label: 'متوسط زمن الكشف',
                            value: '12',
                            unit: 'دقيقة/حالة',
                            footnote: 'أقل من مدة الموعد (15 دقيقة)',
                          ),
                          _MetricCard(
                            icon: Icons.payments_outlined,
                            label: 'تحصيل اليوم',
                            value: '4,500',
                            unit: 'ج.م',
                            footnote: 'شامل الكاش والدفع الإلكتروني',
                            progress: .6,
                          ),
                          _MetricCard(
                            icon: Icons.calendar_month_rounded,
                            label: 'تحصيل الأسبوع',
                            value: '28,400',
                            unit: 'ج.م',
                            footnote: 'من بداية الأسبوع حتى الآن',
                            progress: .6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _DashboardSection(
                    title: 'الإجراءات السريعة',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          _PrimaryActionCard(
                            icon: Icons.medical_services_outlined,
                            title: 'بدء كشف جديد',
                            subtitle: 'ابدأ بالحالة التالية في الدور',
                            onTap: () => _open(const MedicalSessionScreen()),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _QuickActionCard(
                                  icon: Icons.support_agent_rounded,
                                  title: 'إدارة المساعدين',
                                  subtitle: 'أكواد الدعوة والصلاحيات',
                                  onTap: () => _open(const ClinicAssistantsScreen()),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _QuickActionCard(
                                  icon: Icons.medication_outlined,
                                  title: 'دليل الأدوية',
                                  subtitle: 'بحث بالاسم أو المادة',
                                  onTap: () => _open(const MedicineGuideScreen()),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _DashboardSection(
                    title: 'جدول مواعيد اليوم',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _ScheduleCard(
                        onEdit: () => _open(const ManageScheduleScreen()),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  void _setClinicStatus(bool isOpen) {
    setState(() => _clinicOpen = isOpen);
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.clinicOpen,
    required this.onClinicStatusChanged,
    required this.onNotificationsTap,
  });

  final bool clinicOpen;
  final ValueChanged<bool> onClinicStatusChanged;
  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BlocBuilder<DoctorDashboardCubit, DoctorDashboardState>(
          builder: (context, state) {
            final profile = state.profile;
            final photo = state.photo;
            return Row(
              children: [
                AppAvatar(
                  size: 58,
                  initials: profile?.initials ?? 'أح',
                  image: photo == null ? null : MemoryImage(photo),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile == null
                            ? 'أهلاً بك، د. أحمد 👋'
                            : 'أهلاً بك، ${profile.name} 👋',
                        style: AppTextStyles.h2,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        profile?.specialty ?? 'عيادة الباطنية - المنوفية',
                        style: AppTextStyles.bodySecondary,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'الإشعارات',
                  onPressed: onNotificationsTap,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.2),
                    fixedSize: const Size(46, 46),
                  ),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        SectionCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          borderColor: AppColors.fieldBorder,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clinicOpen ? 'العيادة مفتوحة 🟢' : 'العيادة مغلقة 🔴',
                      style: AppTextStyles.body
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      clinicOpen
                          ? 'تستقبل المرضى والحجوزات الآن'
                          : 'الحجوزات الجديدة متوقفة مؤقتاً',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: clinicOpen,
                activeColor: AppColors.primary,
                onChanged: onClinicStatusChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardSection extends StatelessWidget {
  const _DashboardSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
            child: Text(
              title,
              style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.footnote,
    this.progress,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final String footnote;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 238,
      margin: const EdgeInsetsDirectional.only(end: 12),
      child: SectionCard(
        padding: const EdgeInsets.all(14),
        borderColor: AppColors.divider,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _IconTile(icon: icon, size: 34, iconSize: 19),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.bodySecondary
                        .copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    value,
                    style: AppTextStyles.h1.copyWith(
                      fontSize: 25,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    unit,
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (progress != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress!.clamp(0, 1),
                  minHeight: 6,
                  backgroundColor: AppColors.offBackground,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              const SizedBox(height: 7),
            ],
            Text(
              footnote,
              style: AppTextStyles.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryActionCard extends StatelessWidget {
  const _PrimaryActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radius);

    return Material(
      color: AppColors.primary,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _IconTile(
                icon: icon,
                size: 48,
                iconSize: 27,
                backgroundColor: Colors.white.withOpacity(.18),
                iconColor: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.h3.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption
                          .copyWith(color: Colors.white.withOpacity(.9)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded,
                  color: Colors.white, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: AppColors.fieldBorder,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 145),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IconTile(icon: icon, size: 42, iconSize: 24),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const days = [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    final dayName = days[now.weekday - 1];

    return SectionCard(
      padding: const EdgeInsets.all(15),
      borderColor: AppColors.fieldBorder,
      child: Row(
        children: [
          const _IconTile(
            icon: Icons.access_time_rounded,
            size: 44,
            iconSize: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ساعات العمل', style: AppTextStyles.caption),
                const SizedBox(height: 4),
                Text(
                  '$dayName: من 04:00 م حتى 09:00 م',
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CustomButton(
            label: 'تعديل',
            onPressed: onEdit,
            variant: ButtonVariant.outline,
            expanded: false,
            height: 40,
          ),
        ],
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.icon,
    this.size = 42,
    this.iconSize = 24,
    this.backgroundColor = AppColors.primarySoft,
    this.iconColor = AppColors.primary,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: iconSize, color: iconColor),
    );
  }
}