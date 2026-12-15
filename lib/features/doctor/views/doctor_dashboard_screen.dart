import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabibak/features/assistant/cubit/assistants_logic/assistants_cubit.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../notifications/views/doctor_notifications_screen.dart';
import '../cubit/doctor_dashboard_logic/doctor_dashboard_cubit.dart';
import '../models/doctor_dashboard/doctor_dashboard_model.dart';
import 'consultation_screen.dart';
import 'manage_schedule_screen.dart';
import 'pharmacy_catalog_screen.dart';
import 'doctor_navigation.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  /// نافذة صغيرة: إيميل المساعد + إرسال، وتحتها الدعوات والمساعدين.
  void _showInviteDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => AssistantsCubit(),
        child: const _InviteDialog(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DoctorDashboardCubit()..load(),
      child: Directionality(
      textDirection: Directionality.of(context),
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
                  sliver: SliverToBoxAdapter(
                    // السويتش بيقرا الحالة الحقيقية من دوكيومنت الطابور
                    // المشترك (نفس اللي المساعدة شايفاه)، مش متغير محلي.
                    child: BlocBuilder<DoctorDashboardCubit,
                        DoctorDashboardState>(
                      buildWhen: (p, c) =>
                          p.dashboard?.clinicOpen != c.dashboard?.clinicOpen,
                      builder: (context, state) => _DashboardHeader(
                        clinicOpen: state.dashboard?.clinicOpen ?? true,
                        onClinicStatusChanged: (value) => context
                            .read<DoctorDashboardCubit>()
                            .setClinicOpen(value),
                        onNotificationsTap: () =>
                            _open(const DoctorNotificationsScreen()),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _DashboardSection(
                    title: AppLocalizations.of(context)!.todayAtAGlance,
                    child: SizedBox(
                      height: 168,
                      child: BlocBuilder<DoctorDashboardCubit, DoctorDashboardState>(
                        buildWhen: (a, b) => a.dashboard != b.dashboard,
                        builder: (context, state) {
                          final d = state.dashboard;
                                          return ListView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              _MetricCard(
                                icon: Icons.groups_rounded,
                                label: AppLocalizations.of(context)!.todaySCases,
                                value: '${d?.casesTotal ?? 0}',
                                unit: AppLocalizations.of(context)!.cases,
                                footnote:
                                    AppLocalizations.of(context)!.seenWaiting(d?.casesDone ?? 0, d?.casesWaiting ?? 0),
                                progress: d?.casesProgress ?? 0,
                              ),
                              _MetricCard(
                                icon: Icons.payments_outlined,
                                label: AppLocalizations.of(context)!.todaySCollection,
                                value: DoctorDashboardModel.formatNumber(
                                    d?.todayCollection ?? 0),
                                unit: AppLocalizations.of(context)!.egp2,
                                footnote: AppLocalizations.of(context)!.cashAndOnline,
                              ),
                              _MetricCard(
                                icon: Icons.calendar_month_rounded,
                                label: AppLocalizations.of(context)!.thisWeekSCollection,
                                value: DoctorDashboardModel.formatNumber(
                                    d?.weekCollection ?? 0),
                                unit: AppLocalizations.of(context)!.egp2,
                                footnote: AppLocalizations.of(context)!.last7Days,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _DashboardSection(
                    title: AppLocalizations.of(context)!.quickActions,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          _PrimaryActionCard(
                            icon: Icons.medical_services_outlined,
                            title: AppLocalizations.of(context)!.startANewConsultation,
                            subtitle: AppLocalizations.of(context)!.startWithTheNextCase,
                            onTap: () => _open(const MedicalSessionScreen()),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _QuickActionCard(
                                  icon: Icons.support_agent_rounded,
                                  title: AppLocalizations.of(context)!.inviteAnAssistant,
                                  subtitle: AppLocalizations.of(context)!.sendAnInvitationToTheir,
                                  onTap: () => _showInviteDialog(context),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _QuickActionCard(
                                  icon: Icons.medication_outlined,
                                  title: AppLocalizations.of(context)!.medicineGuide,
                                  subtitle: AppLocalizations.of(context)!.searchByNameOrIngredient,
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
                    title: AppLocalizations.of(context)!.todaySAppointments,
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
                            : AppLocalizations.of(context)!.welcome2(
                                LocaleCubit.doctorLabel(profile.name)),
                        style: AppTextStyles.h2,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        LocaleCubit.dv(
                            profile?.specialty ?? 'عيادة الباطنية - المنوفية'),
                        style: AppTextStyles.bodySecondary,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: AppLocalizations.of(context)!.notifications,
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
                      clinicOpen ? AppLocalizations.of(context)!.clinicOpen : AppLocalizations.of(context)!.clinicClosed,
                      style: AppTextStyles.body
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      clinicOpen
                          ? AppLocalizations.of(context)!.acceptingPatientsAndBookingsNow
                          : AppLocalizations.of(context)!.newBookingsAreTemporarilyPaused,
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
    final dayName = LocaleCubit.dv(days[now.weekday - 1]);
    final hours = context.select<DoctorDashboardCubit, DashboardWorkingHours?>(
        (c) => c.state.dashboard?.hoursFor(now));
    final todayText = hours == null
        ? AppLocalizations.of(context)!.clinicClosed2(dayName)
        : AppLocalizations.of(context)!.fromTo(dayName, hours.from, hours.to);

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
                Text(AppLocalizations.of(context)!.workingHours2, style: AppTextStyles.caption),
                const SizedBox(height: 4),
                Text(
                  LocaleCubit.dv(todayText),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CustomButton(
            label: AppLocalizations.of(context)!.edit,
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

/// نافذة دعوة المساعد (بتوفر الكيوبت بتاعها بنفسها).
class _InviteDialog extends StatefulWidget {
  const _InviteDialog();

  @override
  State<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<_InviteDialog> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: BlocConsumer<AssistantsCubit, AssistantsState>(
        listenWhen: (a, b) => a.messageId != b.messageId,
        listener: (context, state) {
          final m = state.message;
          if (m == null) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(m),
            backgroundColor: state.isError ? Colors.red.shade700 : null,
          ));
          if (!state.isError && state.message!.startsWith(AppLocalizations.of(context)!.sent)) {
            _email.clear();
          }
        },
        builder: (context, state) {
          final cubit = context.read<AssistantsCubit>();
          return AlertDialog(
            title: Text(AppLocalizations.of(context)!.inviteAnAssistant),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        AppLocalizations.of(context)!.enterTheAssistantSEmail),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        hintText: 'assistant@example.com',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: state.sending
                            ? null
                            : () => cubit.sendInvite(_email.text),
                        child: Text(
                            state.sending ? AppLocalizations.of(context)!.sending : AppLocalizations.of(context)!.sendInvitation),
                      ),
                    ),
                    if (state.invites.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(AppLocalizations.of(context)!.pendingInvitations,
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      for (final i in state.invites)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(i.email,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.end),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            tooltip: AppLocalizations.of(context)!.cancelInvitation,
                            onPressed: () => cubit.cancelInvite(i.email),
                          ),
                        ),
                    ],
                    if (state.assistants.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(AppLocalizations.of(context)!.linkedAssistants,
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      for (final a in state.assistants)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(a.name.isEmpty ? a.email : a.name),
                          subtitle: a.name.isEmpty ? null : Text(a.email),
                          trailing: IconButton(
                            icon: const Icon(Icons.link_off),
                            tooltip: AppLocalizations.of(context)!.unlink,
                            onPressed: () => cubit.unlinkAssistant(a.uid),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppLocalizations.of(context)!.close),
              ),
            ],
          );
        },
      ),
    );
  }
}