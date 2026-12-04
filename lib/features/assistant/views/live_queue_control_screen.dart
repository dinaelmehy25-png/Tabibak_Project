 import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/queue_ticket_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_loading.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/queue_ticket_tile.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../cubit/assistant_queue_logic/assistant_queue_cubit.dart';
import '../models/queue_control_model.dart';

/// إدارة الطابور التفاعلي: كل الحالة والإجراءات في AssistantQueueCubit (Hive)،
/// والشاشة هنا عرض بس. بيانات العرض التجريبية (المواعيد، بيانات المريض الحالي)
/// لسه ثوابت هنا لحد ما الـ backend يوفرها.
class LiveQueueControlScreen extends StatelessWidget {
  const LiveQueueControlScreen({super.key});

  static const _smartCandidate = 'سعيد حسن'; // أول مريض في القائمة الذكية

  // بيانات تجريبية للمريض الحالي (رقم التذكرة ← السن/النوع/نوع الكشف)
  static const _meta = {10: '42 سنة - ذكر | كشف جديد'};

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AssistantQueueCubit()..load(),
      child: BlocBuilder<AssistantQueueCubit, AssistantQueueState>(
        builder: (context, state) => switch (state) {
          AssistantQueueLoaded s => _loaded(context, s),
          AssistantQueueFailure(:final message) => Scaffold(
              backgroundColor: Colors.white,
              body: ErrorState(message: message, onRetry: context.read<AssistantQueueCubit>().load),
            ),
          _ => const Scaffold(backgroundColor: Colors.white, body: FullScreenLoading()),
        },
      ),
    );
  }

  Widget _loaded(BuildContext context, AssistantQueueLoaded s) {
    final cubit = context.read<AssistantQueueCubit>();
    final isToday = cubit.isTodaySelected;
    final q = s.queue;
    final cur = q.current;
    final next = q.next;
    final remaining = q.waiting.length + (next != null ? 1 : 0) + (cur != null ? 1 : 0);

    // بينفذ الإجراء ويعرض الرسالة اللي رجعها الـ cubit
    Future<void> say(Future<String> action) async {
      final message = await action;
      if (context.mounted) AppToast.show(context, message);
    }

    // 04:30
    String fmt(int secs) =>
        '${(secs ~/ 60).toString().padLeft(2, '0')}:${(secs % 60).toString().padLeft(2, '0')}';

    // الوقت المستغرق مع المريض الحالي (من وقت دخوله)
    final elapsed = cur == null ? 0 : s.now.difference(cur.startedAt ?? s.now).inSeconds;

    // وصف المريض الحالي: التجريبي المعروف وإلا نوع الكشف من التذكرة
    final curMeta = cur == null ? '' : _meta[cur.number] ?? '— | ${cur.visitType}';

    // قايمة تابات "تم الكشف" و"غائب" (نفس الشكل)
    List<Widget> tiles(List<QueueEntryModel> list, String emptyTitle) => [
          if (list.isEmpty)
            EmptyState(title: emptyTitle, icon: Icons.people_outline)
          else
            for (final e in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: QueueTicketTile(ticket: e.ticket),
              ),
        ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AppTopBar(title: 'إدارة الطابور التفاعلي'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // ═══════════ 1) شريط التحديث المباشر ═══════════
          SectionCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              Expanded(
                child: Text('تحديث مباشر 🟢',
                    style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
              ),
              StatusBadge('المتبقي: $remaining مرضى', tone: BadgeTone.filled),
            ]),
          ),
          const SizedBox(height: 12),

          // ═══════════ 1.5) محوّل الأيام (النهارده أو يوم جاي) ═══════════
          SizedBox(
            height: 58,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final (iso, label, date) in AssistantQueueCubit.days)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => cubit.selectDate(iso),
                      child: Container(
                        width: 74,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: cubit.selectedDateIso == iso
                              ? AppColors.primary
                              : Colors.white,
                          borderRadius: BorderRadius.circular(AppTheme.radius),
                          border: Border.all(color: AppColors.fieldBorder),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(label,
                                style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: cubit.selectedDateIso == iso
                                        ? Colors.white
                                        : AppColors.textPrimary)),
                            Text(date,
                                style: AppTextStyles.caption.copyWith(
                                    fontSize: 10,
                                    color: cubit.selectedDateIso == iso
                                        ? Colors.white
                                        : AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (!isToday)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('عرض ليوم قادم — إجراءات الطابور متاحة يوم الكشف بس',
                  textAlign: TextAlign.center, style: AppTextStyles.caption),
            ),
          const SizedBox(height: 16),

          // ═══════════ 2) المريض الحالي بالداخل ═══════════
          SectionCard(
            selected: true,
            child: cur == null
                ? SizedBox(
                    width: double.infinity,
                    child: Column(children: [
                      const Text('🪑', style: AppTextStyles.h1),
                      const SizedBox(height: 4),
                      Text('لا يوجد مريض بالداخل',
                          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                      const Text('اضغط «دخل العيادة الآن» لإدخال المريض التالي',
                          textAlign: TextAlign.center, style: AppTextStyles.caption),
                    ]),
                  )
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    StatusBadge('🩺 المريض الحالي بالداخل - Ticket #${cur.number}',
                        tone: BadgeTone.filled),
                    const SizedBox(height: 12),
                    Text(cur.patientName, style: AppTextStyles.h2),
                    Text(curMeta, style: AppTextStyles.caption),
                    const SizedBox(height: 12),
                    SectionCard(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(children: [
                        Expanded(
                          child: Text('⏱️ الوقت المستغرق:',
                              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        Text('${fmt(elapsed)} دقيقة',
                            textDirection: TextDirection.ltr, style: AppTextStyles.h3),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                        label: '✅ تم الكشف والخروج',
                        height: 48,
                        onPressed: isToday ? () => say(cubit.finishCurrent()) : null),
                    const SizedBox(height: 8),
                    CustomButton(
                      label: '⏸️ انتظر خارجاً / إعادة للطابور',
                      variant: ButtonVariant.outline,
                      height: 48,
                      onPressed: isToday ? () => say(cubit.pauseCurrent()) : null,
                    ),
                  ]),
          ),
          const SizedBox(height: 16),

          // ═══════════ 3) المريض التالي ═══════════
          if (next == null)
            const SectionCard(
              child: SizedBox(
                width: double.infinity,
                child: Text('لا يوجد مرضى آخرون في الطابور.',
                    textAlign: TextAlign.center, style: AppTextStyles.bodySecondary),
              ),
            )
          else
            SectionCard(
              borderColor: AppColors.secondary,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                StatusBadge('المريض التالي #${next.number}', tone: BadgeTone.secondary),
                const SizedBox(height: 8),
                Text(next.patientName, style: AppTextStyles.h3),
                Text('الموعد: ${next.appointmentLabel}',
                    style: AppTextStyles.bodySecondary),
                const SizedBox(height: 12),
                CustomButton(
                    label: '🚪 دخل العيادة الآن',
                    height: 48,
                    onPressed: isToday ? () => say(cubit.enterNext()) : null),
                const SizedBox(height: 8),
                CustomButton(
                  label: '↩️ رجوع للانتظار',
                  variant: ButtonVariant.outline,
                  height: 44,
                  onPressed:
                      isToday ? () => say(cubit.returnNextToWaiting()) : null,
                ),
                const SizedBox(height: 8),
                CustomButton(
                  label: '❌ غائب / لم يحضر',
                  variant: ButtonVariant.danger,
                  height: 48,
                  onPressed: isToday ? cubit.markNextAbsent : null,
                ),
              ]),
            ),
          const SizedBox(height: 16),

          // ═══════════ 4) التابات ═══════════
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              border: Border.all(color: AppColors.fieldBorder),
            ),
            child: Row(children: [
              for (final (i, l) in [
                '⏳ في الانتظار (${q.waiting.length})',
                '✅ تم الكشف (${q.done.length})',
                '🚫 غائب/ملغى (${q.absent.length})',
              ].indexed)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => cubit.selectTab(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: s.tab == i ? AppColors.primary : null,
                        borderRadius: BorderRadius.circular(AppTheme.radius - 4),
                      ),
                      child: Text(l,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: s.tab == i ? Colors.white : AppColors.textSecondary)),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 12),

          // ═══════════ 5) قايمة التاب المختار ═══════════
          if (s.tab == 0) ...[
            if (q.waiting.isEmpty)
              const EmptyState(title: 'لا يوجد مرضى في الانتظار', icon: Icons.people_outline)
            else
              for (final (i, t) in q.waiting.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SectionCard(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Row(children: [
                      // تقديم / تأخير الترتيب
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        InkWell(
                          onTap: isToday ? () => cubit.moveWaiting(i, -1) : null,
                          child: const Icon(Icons.keyboard_arrow_up, color: AppColors.primary),
                        ),
                        InkWell(
                          onTap: isToday ? () => cubit.moveWaiting(i, 1) : null,
                          child: const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
                        ),
                      ]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('#${t.number} - ${t.patientName}',
                              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          if (t.payment == PaymentKind.online)
                            const StatusBadge('مدفوع أونلاين 🟢')
                          else if (t.payment == PaymentKind.cash)
                            const StatusBadge('الدفع في العيادة 🟡', tone: BadgeTone.secondary),
                        ]),
                      ),
                      PopupMenuButton<int>(
                        enabled: isToday,
                        icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
                        onSelected: (k) {
                          if (k == 0) {
                            cubit.moveWaiting(i, 1);
                            AppToast.show(context, 'تم تأجيل الموعد 10 دقائق');
                          } else if (k == 1) {
                            cubit.moveWaiting(i, -1);
                            AppToast.show(context, 'تم تقديم الموعد');
                          } else {
                            say(cubit.markWaitingAbsent(i));
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                              value: 0,
                              child: Text('تأجيل الموعد 10 دقائق', style: AppTextStyles.body)),
                          const PopupMenuItem(
                              value: 1, child: Text('تقديم الموعد', style: AppTextStyles.body)),
                          PopupMenuItem(
                              value: 2,
                              child: Text('تسجيل كغائب',
                                  style: AppTextStyles.body.copyWith(color: AppColors.error))),
                        ],
                      ),
                    ]),
                  ),
                ),
          ] else if (s.tab == 1)
            ...tiles(q.done, 'لا يوجد مرضى تم كشفهم بعد')
          else
            ...tiles(q.absent, 'لا يوجد مرضى غائبون'),

          // ═══════════ 6) تنبيه الشاغر ═══════════
          if (s.absentAlert != null) ...[
            const SizedBox(height: 8),
            SectionCard(
              borderColor: AppColors.secondary,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  '💡 تم تسجيل المريض #${s.absentAlert} كغائب. '
                  'هل تريد دعوة أول مريض في قائمة الانتظار الذكية ($_smartCandidate)؟',
                  style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: '🔔 إرسال إشعار الشاغر الآن',
                  height: 44,
                  onPressed: () {
                    AppToast.show(context, 'أُرسل إشعار الشاغر إلى $_smartCandidate');
                    cubit.dismissAbsentAlert();
                  },
                ),
                const SizedBox(height: 8),
                CustomButton(
                  label: 'تجاهل',
                  variant: ButtonVariant.soft,
                  height: 44,
                  onPressed: cubit.dismissAbsentAlert,
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}
