     import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/storage/hive_service.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/custom_loading.dart';
import '../../../core/widgets/error_state.dart';
import '../cubit/notifications_cubit.dart';
import '../models/notification_model.dart';
import 'notification_kind_ui.dart';
import '../../../l10n/app_localizations.dart';

/// تنبيهات العيادة والمساعد: البيانات من NotificationsCubit المشترك (Hive).
/// فتحها: `Get.to(() => const AssistantNotificationsScreen())`
class AssistantNotificationsScreen extends StatelessWidget {
  const AssistantNotificationsScreen({super.key, this.assistantId = 'me'});

  final String assistantId;

  /// المساعدة بتتابع قناة عيادة دكتورها ('doctor:<uid بتاعه>') — تنبيهات
  /// العيادة (مكان اتفتح لقائمة الانتظار وغيره) بتتبعت على القناة دي عشان
  /// توصل لها وللدكتور بس. لو مفيش ربط ← قناتها القديمة.
  String get _channel {
    final docId = HiveService.assistantDoctorId?.trim() ?? '';
    return docId.isNotEmpty ? 'doctor:$docId' : 'assistant:$assistantId';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit()..load(_channel),
      child: BlocListener<NotificationsCubit, NotificationsState>(
        // رسالة التوست (تحديد الكل كمقروء، تنفيذ الإجراء...)
        listenWhen: (p, c) => p.messageId != c.messageId && c.message != null,
        listener: (context, state) => AppToast.show(context, state.message!),
        child: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) => switch (state.status) {
            NotificationsStatus.ready => _loaded(context, state),
            NotificationsStatus.failure => Scaffold(
                backgroundColor: AppColors.background,
                body: ErrorState(
                  message: AppLocalizations.of(context)!.couldNotLoadTheNotifications,
                  onRetry: context.read<NotificationsCubit>().retry,
                ),
              ),
            _ => const Scaffold(
                backgroundColor: AppColors.background, body: FullScreenLoading()),
          },
        ),
      ),
    );
  }

  Widget _loaded(BuildContext context, NotificationsState s) {
    final cubit = context.read<NotificationsCubit>();
    // كروت الديمو القديمة (ids بتبدأ بـ demo-) متتحسبش ومتتعرضش
    final unread = s.items.where((n) => !n.isRead && !_isDemoCard(n)).length;
    final shown = s.visible.where((n) => !_isDemoCard(n)).toList();
    final bold = AppTextStyles.body.copyWith(
        fontWeight: FontWeight.w700, color: AppColors.textPrimary);
    final normal = AppTextStyles.body.copyWith(
        fontWeight: FontWeight.w600, color: AppColors.textSecondary);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: Column(children: [
          _Header(
            unread: unread,
            onBack: () => Navigator.of(context).maybePop(),
            onMarkAll: unread == 0 ? null : cubit.markAllRead,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 40),
              children: [
                // ═══════════ التابات ═══════════
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Row(children: [
                    _TabPill(s: s, group: null, label: AppLocalizations.of(context)!.all, cubit: cubit),
                    _TabPill(
                        s: s,
                        group: NotificationGroup.appointments,
                        label: AppLocalizations.of(context)!.appointments,
                        cubit: cubit),
                    _TabPill(
                        s: s,
                        group: NotificationGroup.payments,
                        label: AppLocalizations.of(context)!.paymobPayments,
                        cubit: cubit),
                    _TabPill(
                        s: s,
                        group: NotificationGroup.arrivals,
                        label: AppLocalizations.of(context)!.arrivals,
                        cubit: cubit),
                  ]),
                ),

                // ═══════════ التنبيهات ═══════════
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: shown.isEmpty
                      ? const _EmptyCard()
                      : Column(children: [
                          for (final n in shown)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _NotificationCard(
                                n: n,
                                bold: bold,
                                normal: normal,
                                onTap: () => cubit.markRead(n.id),
                                onAction: () => cubit.performAction(n.id),
                              ),
                            ),
                        ]),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

/// كارت ديمو قديم اتزرع في تنبيهات المساعدة؟ (اتمنع زرعه خلاص، وده بس
/// بيخفيه من العرض من غير ما يتمسح أي داتا متسجلة)
bool _isDemoCard(NotificationModel n) => n.id.startsWith('demo-');

/// الهيدر: شريط teal بحواف سفلية دايرية، رجوع، العنوان، عدّاد الجديد وتحديد الكل.
class _Header extends StatelessWidget {
  const _Header({required this.unread, required this.onBack, required this.onMarkAll});

  final int unread;
  final VoidCallback onBack;
  final VoidCallback? onMarkAll;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 20, 16, 20),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Material(
            color: Colors.white.withOpacity(.14),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                    color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(AppLocalizations.of(context)!.clinicAndAssistantNotifications,
                style: AppTextStyles.h2
                    .copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            // Expanded: النص الطويل يتقصّر والزرار يفضل في مكانه.
            Expanded(
              child: Text(unread > 0 ? AppLocalizations.of(context)!.youHaveNewNotifications(unread) : AppLocalizations.of(context)!.noNewNotifications,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySecondary
                      .copyWith(color: AppColors.blobA, fontWeight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: onMarkAll,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white54,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text(AppLocalizations.of(context)!.markAllAsRead,
                  style: AppTextStyles.bodySecondary
                      .copyWith(color: onMarkAll == null ? Colors.white54 : Colors.white, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// زرار تاب بعدّاد الغير مقروء.
class _TabPill extends StatelessWidget {
  const _TabPill({required this.s, required this.group, required this.label, required this.cubit});

  final NotificationsState s;
  final NotificationGroup? group;
  final String label;
  final NotificationsCubit cubit;

  @override
  Widget build(BuildContext context) {
    final on = s.tab == group;
    final n = s.items
        .where((x) =>
            !x.isRead &&
            !_isDemoCard(x) &&
            (group == null || x.kind.group == group))
        .length;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: GestureDetector(
        onTap: () => cubit.selectTab(group),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: on ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: on ? AppColors.primary : AppColors.fieldBorder),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label,
                style: AppTextStyles.bodySecondary.copyWith(
                    fontWeight: FontWeight.w700,
                    color: on ? Colors.white : AppColors.textSecondary)),
            if (n > 0) ...[
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? Colors.white.withOpacity(.25) : AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('$n',
                    style: AppTextStyles.badge
                        .copyWith(color: on ? Colors.white : AppColors.secondary)),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

/// كارت التنبيه: العاجل بحدود أغمق وخلفية accentSoft، وزرار الإجراء تحته.
class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.n,
    required this.bold,
    required this.normal,
    required this.onTap,
    required this.onAction,
  });

  final NotificationModel n;
  final TextStyle bold;
  final TextStyle normal;
  final VoidCallback onTap;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final badge = n.isDone ? n.doneBadge : n.badge;
    return Material(
      color: n.urgent ? AppColors.accentSoft : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: n.urgent ? AppColors.secondary : AppColors.fieldBorder,
              width: n.urgent ? 1.5 : 1,
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: n.urgent ? Colors.white : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(n.isDone ? Icons.check : n.kind.icon,
                    color: n.urgent ? AppColors.secondary : AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Text.rich(TextSpan(
                        children: notificationSpans(n.displayBody, n.highlights, bold: bold),
                        style: !n.isRead ? bold : normal,
                      )),
                    ),
                    if (!n.isRead)
                      Container(
                        margin: const EdgeInsetsDirectional.only(start: 8, top: 8),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: n.urgent ? AppColors.secondary : AppColors.primary,
                        ),
                      ),
                  ]),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (badge != null) _Pill(badge, check: n.isDone || n.kind == NotificationKind.payment),
                      Text(n.timeLabel(), style: AppTextStyles.caption),
                    ],
                  ),
                ]),
              ),
            ]),
            // زرار الإجراء (للتنبيه العاجل بس)
            if (n.actionLabel != null && !n.isDone) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(n.actionLabel!,
                      style: AppTextStyles.body
                          .copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

/// شارة صغيرة (دفع / وصول / تم الإخطار).
class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.check = false});

  final String text;
  final bool check;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (check) ...[
          const Icon(Icons.check, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
        ],
        Text(text, style: AppTextStyles.badge.copyWith(color: AppColors.primary)),
      ]),
    );
  }
}

/// حالة «لا توجد تنبيهات».
class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Column(children: [
        const Text('🔔', style: TextStyle(fontSize: 30)),
        const SizedBox(height: 8),
        Text(AppLocalizations.of(context)!.noNotificationsHere,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(AppLocalizations.of(context)!.weWillTellYouAs, style: AppTextStyles.bodySecondary),
      ]),
    );
  }
}
