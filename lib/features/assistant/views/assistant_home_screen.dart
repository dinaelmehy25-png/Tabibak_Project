   import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/queue_ticket_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart'; // RoundIconButton
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_loading.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../notifications/views/assistant_notifications_screen.dart';
import '../cubit/assistant_home_logic/assistant_home_cubit.dart';
import '../models/assistant_home_model.dart';
import 'assistant_profile_screen.dart';
import 'booking_approval_requests_screen.dart';
import 'live_queue_control_screen.dart';
import 'manual_cash_booking_screen.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

/// لوحة المساعد: البيانات من AssistantHomeCubit (Hive). الكود مرتب من فوق لتحت.
class AssistantHomeScreen extends StatelessWidget {
  const AssistantHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AssistantHomeCubit()..load(),
      child: BlocBuilder<AssistantHomeCubit, AssistantHomeState>(
        builder: (context, state) => switch (state) {
          AssistantHomeLoaded s => _loaded(context, s),
          AssistantHomeFailure(:final message) => Scaffold(
              backgroundColor: Colors.white,
              body: ErrorState(message: message, onRetry: context.read<AssistantHomeCubit>().load),
            ),
          _ => const Scaffold(backgroundColor: Colors.white, body: FullScreenLoading()),
        },
      ),
    );
  }

  Widget _loaded(BuildContext context, AssistantHomeLoaded s) {
    final cubit = context.read<AssistantHomeCubit>();
    final q = s.queue;
    final cur = q.current;
    final next = q.next;

    // التنقل (GetX)
    void openManualBooking() => Get.to(() => const ManualCashBookingScreen());
    void openQueue() => Get.to(() => const LiveQueueControlScreen());
    void openApprovals() => Get.to(() => const BookingApprovalRequestsScreen());
    void openNotifications() => Get.to(() => const AssistantNotificationsScreen());
    void openProfile() => Get.to(() => const AssistantProfileScreen());

    // بينفذ الإجراء ويعرض الرسالة اللي رجعها الـ cubit
    Future<void> say(Future<String> action) async {
      final message = await action;
      if (context.mounted) AppToast.show(context, message);
    }

    // 2,800
    String money(int n) => NumberFormat.decimalPattern('en').format(n);

    StatusBadge? payBadge(PaymentKind p) => switch (p) {
          PaymentKind.online => StatusBadge(AppLocalizations.of(context)!.paidOnline),
          PaymentKind.cash => StatusBadge(AppLocalizations.of(context)!.cashAtTheClinic),
          PaymentKind.none => null,
        };

    // عنوان قسم (بيتكرر 3 مرات)
    Widget title(String text, {Widget? trailing}) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: Row(children: [
            Expanded(child: Text(text, style: AppTextStyles.h2)),
            if (trailing != null) trailing,
          ]),
        );

    final curPay = cur == null ? null : payBadge(cur.payment);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            // ═══════════ 1) الهيدر ═══════════
            Row(children: [
              GestureDetector(
                onTap: openProfile,
                child: AppAvatar(
                  initials: s.assistantName.isEmpty ? null : s.assistantName.substring(0, 1),
                  image: s.avatarPath == null ? null : FileImage(File(s.avatarPath!)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(AppLocalizations.of(context)!.welcome3(s.assistantName.trim().split(RegExp(r'\s+')).first), style: AppTextStyles.h2),
                  Text(s.clinicName, style: AppTextStyles.caption),
                ]),
              ),
              Stack(clipBehavior: Clip.none, children: [
                RoundIconButton(icon: Icons.notifications_none, onPressed: openNotifications),
                if (s.unreadNotifications > 0)
                  PositionedDirectional(
                    top: -4,
                    start: -4,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: AppColors.secondary,
                      child: Text('${s.unreadNotifications}',
                          style: AppTextStyles.badge.copyWith(color: Colors.white)),
                    ),
                  ),
              ]),
            ]),
            const SizedBox(height: 16),

            // ═══════════ 2) حالة العيادة ═══════════
            SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(q.clinicOpen ? AppLocalizations.of(context)!.clinicIsOpen : AppLocalizations.of(context)!.clinicClosed,
                        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                    Text(q.clinicOpen ? AppLocalizations.of(context)!.theQueueIsOpenFor : AppLocalizations.of(context)!.theQueueIsPaused,
                        style: AppTextStyles.caption),
                  ]),
                ),
                Switch(
                  value: q.clinicOpen,
                  onChanged: cubit.setClinicOpen,
                  activeColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                ),
              ]),
            ),
            const SizedBox(height: 12),

            // ═══════════ 3) كروت الإحصائيات ═══════════
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // (أيقونة، عنوان، قيمة، وصف)
                for (final (i, st) in [
                  ('👥', AppLocalizations.of(context)!.todaySAttendance, AppLocalizations.of(context)!.patients3(q.entered + q.waitingCount, q.capacity),
                      AppLocalizations.of(context)!.enteredWaiting(q.entered, q.waitingCount)),
                  ('💵', AppLocalizations.of(context)!.cashCollected, AppLocalizations.of(context)!.egp(money(q.cashTotal)), AppLocalizations.of(context)!.finalAmountAtTheClinic),
                  ('⏳', AppLocalizations.of(context)!.smartWaitlist, AppLocalizations.of(context)!.patients4(s.waitlistCount), AppLocalizations.of(context)!.waitingForOpenings),
                ].indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: SectionCard(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      child: Column(children: [
                        Text(st.$1, style: AppTextStyles.h2),
                        const SizedBox(height: 8),
                        Text(st.$2,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(st.$3,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: AppTextStyles.bodySecondary.copyWith(
                                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(st.$4,
                            textAlign: TextAlign.center, maxLines: 3, style: AppTextStyles.caption),
                      ]),
                    ),
                  ),
                ],
              ]),
            ),

            // ═══════════ 4) الإجراءات السريعة ═══════════
            title(AppLocalizations.of(context)!.quickActions),
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // (أيقونة، عنوان)
                for (final (i, a) in [
                  ('➕', AppLocalizations.of(context)!.newManualBooking),
                  ('📋', AppLocalizations.of(context)!.manageTheQueue),
                  ('✅', AppLocalizations.of(context)!.confirmBooking),
                ].indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: SectionCard(
                      onTap: [openManualBooking, openQueue, openApprovals][i],
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                      child: Column(children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.iconDisc,
                            borderRadius: BorderRadius.circular(AppTheme.radius),
                          ),
                          child: Text(a.$1, style: AppTextStyles.h2),
                        ),
                        const SizedBox(height: 8),
                        Text(a.$2,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      ]),
                    ),
                  ),
                ],
              ]),
            ),

            // ═══════════ 5) المريض الحالي بالداخل ═══════════
            title(AppLocalizations.of(context)!.currentPatientInside),
            SectionCard(
              selected: true,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (cur != null) ...[
                  Row(children: [
                    Flexible(
                      child: StatusBadge(AppLocalizations.of(context)!.ticketInsideNow(cur.number),
                          tone: BadgeTone.filled),
                    ),
                    const Spacer(),
                    if (cur.startedAt != null)
                      Text('⏱️ ${DateFormatter.relative(cur.startedAt!, now: s.now)}',
                          style: AppTextStyles.caption),
                  ]),
                  const SizedBox(height: 12),
                  Text(cur.patientName, style: AppTextStyles.h2),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text(LocaleCubit.dv(cur.visitType), style: AppTextStyles.caption),
                    if (curPay != null) ...[const SizedBox(width: 8), curPay],
                  ]),
                ] else
                  SizedBox(
                    width: double.infinity,
                    child: Column(children: [
                      const Text('🪑', style: AppTextStyles.h1),
                      const SizedBox(height: 4),
                      Text(AppLocalizations.of(context)!.noPatientInside,
                          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                    ]),
                  ),
                const SizedBox(height: 16),
                CustomButton(
                  label: !q.clinicOpen
                      ? AppLocalizations.of(context)!.theClinicIsClosed
                      : next == null
                          ? AppLocalizations.of(context)!.noPatientsWaiting
                          : AppLocalizations.of(context)!.callTheNextPatient(next.number),
                  height: 48,
                  onPressed: (!q.clinicOpen || next == null) ? null : () => say(cubit.advance()),
                ),
              ]),
            ),

            // ═══════════ 6) قائمة الانتظار الذكية ═══════════
            title(AppLocalizations.of(context)!.smartWaitlist,
                trailing: TextButton(
                  onPressed: cubit.toggleWaitlist,
                  child: Text(s.waitlistExpanded ? AppLocalizations.of(context)!.showLess : AppLocalizations.of(context)!.showAll,
                      style: AppTextStyles.bodySecondary.copyWith(
                          color: AppColors.primary, fontWeight: FontWeight.w700)),
                )),
            if (s.waitlist.isEmpty)
              SectionCard(
                child: SizedBox(
                  width: double.infinity,
                  child: Text(AppLocalizations.of(context)!.noPatientsWaiting2,
                      textAlign: TextAlign.center, style: AppTextStyles.bodySecondary),
                ),
              )
            else
              for (final (i, e) in s.visibleWaitlist.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _WaitlistTile(entry: e, index: i, now: s.now),
                ),
          ],
        ),
      ),

      // ═══════════ 7) الزرار الثابت تحت ═══════════
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: CustomButton(
              label: AppLocalizations.of(context)!.checkInANewWalk,
              height: 48,
              onPressed: openManualBooking,
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت مريض في القائمة الذكية.
class _WaitlistTile extends StatelessWidget {
  const _WaitlistTile({required this.entry, required this.index, required this.now});

  final WaitlistEntryModel entry;
  final int index; // من 0
  final DateTime now;

  /// نوع الكشف بالعربي للشيب. القيمة الخام جاية من تطبيق المريض
  /// (typeKey بتاع نوع الحجز: clinic / clinic_pay_at_clinic)، وأي قيمة
  /// تانية بتتعرض زي ما هي والفاضي مبيتعرضش.
  static String _typeLabel(BuildContext context, String raw) {
    switch (raw.trim()) {
      case 'clinic':
        return AppLocalizations.of(context)!.clinicVisitPaidOnline;
      case 'clinic_pay_at_clinic':
        return AppLocalizations.of(context)!.clinicVisitPayAtThe;
      default:
        return raw.trim();
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeLabel = _typeLabel(context, entry.consultationType);
    return SectionCard(
      padding: const EdgeInsets.all(12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Text('${index + 1}', style: AppTextStyles.badge.copyWith(color: AppColors.primary)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry.patientName,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
            if (entry.doctorName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(entry.doctorName, style: AppTextStyles.caption),
            ],
            const SizedBox(height: 6),
            // الـ 3 شارات دايمًا في سطر واحد: لو العرض ضاق بتصغر شوية بدل ما تنزل سطر
            Row(children: [
              for (final (i, chip) in [
                if (entry.date.isNotEmpty) StatusBadge('📅 ${LocaleCubit.dv(entry.date)}', tone: BadgeTone.secondary),
                if (typeLabel.isNotEmpty) StatusBadge(typeLabel),
                if (entry.joinedAt != null)
                  StatusBadge('⏱️ ${DateFormatter.relative(entry.joinedAt!, now: now)}'),
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: chip)),
              ],
            ]),
          ]),
        ),
      ]),
    );
  }
}
