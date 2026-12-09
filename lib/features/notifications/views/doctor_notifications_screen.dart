import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_toast.dart';
import '../../doctor/views/doctor_dashboard_screen.dart';

import '../../doctor/views/manage_schedule_screen.dart';
import '../cubit/notifications_cubit.dart';
import '../models/notification_model.dart';
import 'notification_kind_ui.dart';
import '../../../l10n/app_localizations.dart';

/// شاشة تنبيهات الطبيب.
/// فتحها: `Get.to(() => const DoctorNotificationsScreen())`
class DoctorNotificationsScreen extends StatelessWidget {
  const DoctorNotificationsScreen({super.key, this.doctorId = 'me'});

  final String doctorId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit()..load('doctor:$doctorId'),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationsCubit, NotificationsState>(
      listenWhen: (p, c) => p.messageId != c.messageId && c.message != null,
      listener: (context, state) => AppToast.show(context, state.message!),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) => switch (state.status) {
                NotificationsStatus.initial || NotificationsStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                NotificationsStatus.failure => Center(
                    child: Text(AppLocalizations.of(context)!.couldNotLoadTheNotifications,
                        style: AppTextStyles.body),
                  ),
                NotificationsStatus.ready => _Content(state: state),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});

  final NotificationsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationsCubit>();
    final cardColor = Theme.of(context).cardColor;

    return Column(
      children: [
        _NotificationsHeader(
          unreadCount: state.unreadCount(),
          onBack: () => Navigator.maybePop(context),
          onMarkAllRead: cubit.markAllRead,
        ),
        Expanded(
          child: state.items.isEmpty
              ? const _EmptyNotificationsState()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  itemCount: state.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    return _NotificationCard(
                      item: item,
                      cardColor: cardColor,
                      onTap: () => _openLinkedScreen(context, item),
                      onAction: item.actionLabel == null
                          ? null
                          : () => _openLinkedScreen(context, item),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// صفحة الدكتور المرتبطة بكل نوع تنبيه. null = مفيش صفحة مرتبطة.
  Widget? _screenFor(NotificationKind kind) => switch (kind) {
        NotificationKind.dailyReport => const DoctorDashboardScreen(),
        NotificationKind.cancellation ||
        NotificationKind.booking ||
        NotificationKind.appointmentConfirmed ||
        NotificationKind.scheduleChange =>
          const ManageScheduleScreen(),
        NotificationKind.assistantActivity => const DoctorDashboardScreen(),
        _ => null,
      };

  /// الضغط على الكارت أو زراره: تحديد كمقروء وفتح الصفحة المرتبطة لو موجودة.
  void _openLinkedScreen(BuildContext context, NotificationModel item) {
    context.read<NotificationsCubit>().markRead(item.id);
    final screen = _screenFor(item.kind);
    if (screen == null) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

// ───────────────────────── Widgets (UI only) ─────────────────────────

class _NotificationsHeader extends StatelessWidget {
  const _NotificationsHeader({
    required this.unreadCount,
    required this.onBack,
    required this.onMarkAllRead,
  });

  final int unreadCount;
  final VoidCallback onBack;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: AppLocalizations.of(context)!.back,
                onPressed: onBack,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: .14),
                  foregroundColor: Colors.white,
                  fixedSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.arrow_forward_ios_rounded),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.doctorNotifications,
                  style: AppTextStyles.h2.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (unreadCount > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 28),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '$unreadCount',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  unreadCount > 0
                      ? AppLocalizations.of(context)!.youHaveNewNotifications(unreadCount)
                      : AppLocalizations.of(context)!.noNewNotifications,
                  style: AppTextStyles.bodySecondary.copyWith(
                    color: AppColors.blobA,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: unreadCount == 0 ? null : onMarkAllRead,
                child: Text(
                  AppLocalizations.of(context)!.markAllAsRead,
                  style: AppTextStyles.bodySecondary.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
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

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.cardColor,
    required this.onTap,
    this.onAction,
  });

  final NotificationModel item;
  final Color cardColor;
  final VoidCallback onTap;
  final VoidCallback? onAction;

  static Color _toneColor(NotificationTone tone) => switch (tone) {
        NotificationTone.alert => AppColors.accent,
        NotificationTone.success => AppColors.tealDeep,
        NotificationTone.info => AppColors.primary,
      };

  static Color _toneBackground(NotificationTone tone) => switch (tone) {
        NotificationTone.alert => AppColors.accentSoft,
        NotificationTone.success => AppColors.primarySoft,
        NotificationTone.info => AppColors.background,
      };

  @override
  Widget build(BuildContext context) {
    final tone = item.kind.tone;
    final toneColor = _toneColor(tone);
    final isInfo = tone == NotificationTone.info;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isInfo ? cardColor : _toneBackground(tone),
            borderRadius: BorderRadius.circular(AppTheme.radius),
            border: Border.all(
              color: isInfo
                  ? AppColors.fieldBorder
                  : toneColor.withValues(alpha: .65),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: .05),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isInfo ? AppColors.primarySoft : cardColor,
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: Icon(item.kind.icon, color: toneColor, size: 25),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: AppTextStyles.h3.copyWith(
                                  color: isInfo
                                      ? AppColors.textPrimary
                                      : toneColor,
                                  fontWeight: item.isRead
                                      ? FontWeight.w600
                                      : FontWeight.w800,
                                ),
                              ),
                            ),
                            if (!item.isRead) ...[
                              const SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: toneColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        RichText(
                          text: TextSpan(
                            style: AppTextStyles.bodySecondary.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.6,
                            ),
                            children:
                                notificationSpans(item.body, item.highlights),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.timeLabel(),
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (item.actionLabel != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onAction,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                          color: AppColors.primary, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radius),
                      ),
                    ),
                    child: Text(
                      item.actionLabel!,
                      style: AppTextStyles.button
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNotificationsState extends StatelessWidget {
  const _EmptyNotificationsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              size: 52,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.noNotificationsRightNow,
              style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
