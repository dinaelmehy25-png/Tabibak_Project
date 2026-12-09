    import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_loading.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../cubit/booking_approval_logic/booking_approval_cubit.dart';
import '../models/booking_approval_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

// أسباب الرفض: (العنوان، رسالة الاعتذار)
const _reasons = [
  ('الموعد غير متوفر بالعيادة',
      'نعتذر، الموعد المطلوب لم يعد متاحاً في العيادة. يمكنك اختيار موعد آخر من التطبيق.'),
  ('طوارئ / اعتذار الطبيب عن الفترة',
      'نعتذر، الطبيب غير متاح خلال هذه الفترة لظرف طارئ. يمكنك حجز موعد بديل.'),
  ('بيانات الحجز غير مكتملة',
      'تعذّر تأكيد الحجز لعدم اكتمال البيانات. برجاء إعادة الحجز مع استكمال بياناتك.'),
];

/// سطر الموعد في كارت الطلب: تاريخ الطلب نفسه (dateIso) + ميعاد الحجز.
/// قبل كده كان بياخد «غداً» من الـ state، فكان بيوري تاريخ مش تاريخ الطلب.
String _scheduleLine(BuildContext context, BookingApprovalModel r) {
  final d = BookingApprovalCubit.dateLabel(r.dateIso, fallback: r.date);
  return d.isEmpty ? AppLocalizations.of(context)!.at2(LocaleCubit.dv(r.time)) : AppLocalizations.of(context)!.at3(LocaleCubit.dv(d), LocaleCubit.dv(r.time));
}

/// تأكيد حجز الكاش: البيانات من BookingApprovalCubit (Hive).
/// الشاشة UI بس، مفيش فيها حالة.
class BookingApprovalRequestsScreen extends StatelessWidget {
  const BookingApprovalRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BookingApprovalCubit()..load(),
      child: BlocBuilder<BookingApprovalCubit, BookingApprovalState>(
        builder: (context, state) => switch (state) {
          BookingApprovalLoaded s => _loaded(context, s),
          BookingApprovalFailure(:final message) => Scaffold(
              backgroundColor: Colors.white,
              body: ErrorState(
                  message: message, onRetry: context.read<BookingApprovalCubit>().load),
            ),
          _ => const Scaffold(backgroundColor: Colors.white, body: FullScreenLoading()),
        },
      ),
    );
  }

  Widget _loaded(BuildContext context, BookingApprovalLoaded s) {
    final cubit = context.read<BookingApprovalCubit>();
    final shown = s.requests;

    // بينفذ الإجراء ويعرض الرسالة اللي رجعها الـ cubit
    Future<void> say(Future<String> action) async {
      final message = await action;
      if (context.mounted) AppToast.show(context, message);
    }

    // الرفض: شيت اختيار السبب الأول، وبعد الإرسال بنرفض من الـ cubit
    Future<void> reject(BookingApprovalModel r) async {
      final reason = await showAppBottomSheet<String>(
        context,
        title: AppLocalizations.of(context)!.rejectSRequest(r.name),
        message: AppLocalizations.of(context)!.writeTheReasonForRejection,
        actions: const [],
        body: const _RejectSheet(),
      );
      if (reason == null || reason.trim().isEmpty || !context.mounted) return;
      say(cubit.reject(r.id, reason: reason));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppTopBar(title: AppLocalizations.of(context)!.confirmCashBookings),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // ═══════════ 1) عدّاد الطلبات ═══════════
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusBadge(AppLocalizations.of(context)!.pendingRequests(s.requests.length), tone: BadgeTone.filled),
          ),
          const SizedBox(height: 8),
          Text(AppLocalizations.of(context)!.cashBookingsWaitingForYour,
              style: AppTextStyles.caption),
          const SizedBox(height: 12),

          if (s.requests.isEmpty)
            // ═══════════ حالة: مفيش طلبات ═══════════
            EmptyState(
              title: 'لا توجد طلبات حجز معلقة حالياً!\nجميع الحجوزات مؤكدة ✅',
              icon: Icons.task_alt,
              actionLabel: AppLocalizations.of(context)!.reloadTheDemoRequests,
              onAction: cubit.reseed,
            )
          else ...[
            // ═══════════ 3) قبول الكل ═══════════
            CustomButton(
              label: AppLocalizations.of(context)!.acceptAllInOneTap(shown.length),
              variant: ButtonVariant.outline,
              height: 48,
              onPressed: shown.isEmpty ? null : () => say(cubit.acceptAll()),
            ),
            const SizedBox(height: 16),

            // ═══════════ 4) كروت الطلبات ═══════════
            if (shown.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text(AppLocalizations.of(context)!.noRequestsInThisCategory,
                    textAlign: TextAlign.center, style: AppTextStyles.bodySecondary),
              )
            else
              for (final r in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: SectionCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      // المريض
                      Row(children: [
                        AppAvatar(initials: r.name[0]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(r.name,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                            Text(r.meta, style: AppTextStyles.caption),
                          ]),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      StatusBadge(
                        r.fromApp ? AppLocalizations.of(context)!.bookedFromTheApp : AppLocalizations.of(context)!.viaTheWaitlist,
                        tone: r.fromApp ? BadgeTone.primary : BadgeTone.secondary,
                      ),
                      const SizedBox(height: 12),

                      // تفاصيل الموعد والدفع
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(AppTheme.radius),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_scheduleLine(context, r),
                              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Text(AppLocalizations.of(context)!.egp3(LocaleCubit.dv(r.type), r.price),
                              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('💳 ', style: AppTextStyles.body),
                            Flexible(
                              child: StatusBadge(AppLocalizations.of(context)!.waitingForPaymentAtThe, tone: BadgeTone.secondary),
                            ),
                          ]),
                        ]),
                      ),
                      const SizedBox(height: 16),

                      CustomButton(
                        label: AppLocalizations.of(context)!.acceptAndConfirmTheAppointment,
                        color: AppColors.secondary,
                        height: 48,
                        onPressed: () => say(cubit.accept(r.id)),
                      ),
                      const SizedBox(height: 8),
                      CustomButton(
                        label: AppLocalizations.of(context)!.rejectTheRequest,
                        variant: ButtonVariant.danger,
                        height: 48,
                        onPressed: () => reject(r),
                      ),
                    ]),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

// ═══════════ 5) محتوى شيت الرفض ═══════════
// (الاسم والرسالة العامة بيتحطوا من showAppBottomSheet، وده بيتحكم في الاختيار والرسالة والأزرار)
class _RejectSheet extends StatefulWidget {
  const _RejectSheet();

  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  final _msg = TextEditingController();
  int _sel = -1;

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // أسباب الرفض
          for (final (i, r) in _reasons.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                onTap: () => setState(() {
                  _sel = i;
                  _msg.text = r.$2; // الرسالة بتتملي تلقائي وتقدر تعدّلها
                }),
                selected: _sel == i,
                borderColor: _sel == i ? null : AppColors.fieldBorder,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: _sel == i ? AppColors.primary : AppColors.textDisabled, width: 2),
                    ),
                    child: _sel == i
                        ? Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                                color: AppColors.primary, shape: BoxShape.circle),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(r.$1,
                        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ),
          const SizedBox(height: 8),

          // رسالة الإشعار للمريض
          CustomTextField(
            label: AppLocalizations.of(context)!.notificationMessageToThePatient,
            hint: AppLocalizations.of(context)!.writeACustomMessageTo,
            controller: _msg,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
          ),

          const SizedBox(height: 16),

          CustomButton(
            label: AppLocalizations.of(context)!.sendApology,
            variant: ButtonVariant.danger,
            height: 48,
            onPressed: _msg.text.trim().isEmpty
                ? null
                : () => Navigator.of(context).pop(_msg.text.trim()),
          ),
          const SizedBox(height: 8),
          CustomButton(
            label: AppLocalizations.of(context)!.cancel,
            variant: ButtonVariant.outline,
            height: 44,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ]),
      ),
    );
  }
}
