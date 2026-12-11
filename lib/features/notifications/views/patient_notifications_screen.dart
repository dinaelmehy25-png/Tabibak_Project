import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/doctor/models/e_prescription/prescription_model.dart';
import 'package:tabibak/features/notifications/cubit/notifications_cubit.dart';
import 'package:tabibak/features/patient/models/booking_%20result_model_demo/booking_doctor.dart';
import 'package:tabibak/features/patient/models/published_doctors_model.dart';
import 'package:tabibak/features/patient/views/book_appointment_screen.dart';

import '../../notifications/models/notification_model.dart';
import '../../notifications/views/notification_kind_ui.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

class PatientAlertsScreen extends StatelessWidget {
  const PatientAlertsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit()..load(ClinicSyncService.patientKey),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F8F8),
          body: SafeArea(
            child: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                if (state.status == NotificationsStatus.failure) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                            AppLocalizations.of(context)!
                                .couldNotLoadTheNotifications,
                            style: TextStyle(fontFamily: 'Cairo')),
                        TextButton(
                          onPressed: context.read<NotificationsCubit>().retry,
                          child: Text(AppLocalizations.of(context)!.retry,
                              style: TextStyle(fontFamily: 'Cairo')),
                        ),
                      ],
                    ),
                  );
                }
                if (state.status != NotificationsStatus.ready) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _body(context, state);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, NotificationsState state) {
    final cubit = context.read<NotificationsCubit>();
    final unread = state.unreadCount();
    final allRead = unread == 0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            ' Patient Alerts',
            style: TextStyle(
              color: Color(0xFF113F42),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // Header Card
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 18.0, vertical: 20.0),
            decoration: BoxDecoration(
              color: const Color(0xFF1B7A7E),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.notifications_rounded,
                              color: Colors.white, size: 24),
                          SizedBox(width: 8),
                          // Flexible + maxLines: العنوان الطويل يتقصّر بدل ما يعمل overflow.
                          Flexible(
                            child: Text(
                              AppLocalizations.of(context)!
                                  .alertsAndNotifications,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // زرار الرجوع (كان شكل بس من غير ضغط)
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                        ),
                        child: const Icon(Icons.chevron_right_rounded,
                            color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: allRead ? null : cubit.markAllRead,
                      child: Text(
                        AppLocalizations.of(context)!.markAllAsRead,
                        style: TextStyle(
                          color: allRead
                              ? Colors.white.withOpacity(0.55)
                              : Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                    Text(
                      allRead
                          ? AppLocalizations.of(context)!.noNewNotifications
                          : AppLocalizations.of(context)!
                              .unreadNotifications(unread),
                      style: const TextStyle(
                        color: Color(0xFFEAF5F5),
                        fontSize: 13,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Filter Tabs (الكل، المواعيد، قائمة الانتظار)
          Row(
            children: [
              Expanded(
                  child: _tab(context, null, AppLocalizations.of(context)!.all,
                      state.unreadCount(), state.tab == null)),
              const SizedBox(width: 6),
              Expanded(
                  child: _tab(
                      context,
                      NotificationGroup.appointments,
                      AppLocalizations.of(context)!.appointments,
                      state.unreadCount(NotificationGroup.appointments),
                      state.tab == NotificationGroup.appointments)),
              const SizedBox(width: 6),
              Expanded(
                  child: _tab(
                      context,
                      NotificationGroup.queue,
                      AppLocalizations.of(context)!.waitlist,
                      state.unreadCount(NotificationGroup.queue),
                      state.tab == NotificationGroup.queue)),
            ],
          ),
          const SizedBox(height: 16),

          // Cards
          if (state.visible.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(AppLocalizations.of(context)!.noNotificationsHere,
                    style: TextStyle(fontFamily: 'Cairo')),
              ),
            )
          else
            for (final n in state.visible) ...[
              _alertCard(context, n),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _tab(BuildContext context, NotificationGroup? group, String title,
      int count, bool isSelected) {
    return GestureDetector(
      onTap: () => context.read<NotificationsCubit>().selectTab(group),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1B7A7E) : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xFF1B7A7E), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF1B7A7E),
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? Colors.white.withOpacity(0.3)
                      : const Color(0xFFEAF5F5),
                ),
                child: Center(
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color:
                          isSelected ? Colors.white : const Color(0xFF1B7A7E),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// زرار «تأكيد الحجز الآن» في إشعار «موعد متاح»: يفتح شاشة الحجز على نفس
  /// الدكتور واليوم والمعاد اللي اتاح، عشان المريض يكمل التأكيد والدفع
  /// (بدل ما الزرار كان بيقفل الكارت بس). بيانات الدكتور بتتجاب من الأطباء
  /// المنشورين بالاسم، ولو مش موجود يتبنى كارت باسمه من الإشعار نفسه.
  void _openOfferedSlot(NotificationModel n) {
    final doctorName = n.data['doctorName']?.toString() ?? '';
    if (doctorName.isEmpty) return;
    BookingDoctor? doctor;
    for (final d in PublishedDoctorsModel.docs()) {
      if (d['name']?.toString() == doctorName) {
        doctor = BookingDoctor(
          id: d['id']?.toString() ?? '',
          name: doctorName,
          specialty: (d['title']?.toString().trim().isNotEmpty == true)
              ? d['title'].toString()
              : (d['specialty']?.toString() ?? ''),
          location: d['address']?.toString() ?? '',
          rating: (d['rating'] as num?)?.toDouble() ?? 4.5,
          price: (d['price'] as num?)?.toInt() ?? 350,
        );
        break;
      }
    }
    doctor ??= BookingDoctor(
      id: '',
      name: doctorName,
      specialty: '',
      location: '',
      rating: 4.5,
      price: 350,
    );
    Get.to(() => BookAppointmentScreen(
          doctor: doctor,
          initialDate: n.data['date']?.toString(),
          initialTime: n.data['time']?.toString(),
        ));
  }

  Widget _alertCard(BuildContext context, NotificationModel n) {
    final cubit = context.read<NotificationsCubit>();
    final bold = const TextStyle(
      color: Color(0xFF113F42),
      fontSize: 12.5,
      fontWeight: FontWeight.bold,
      fontFamily: 'Cairo',
    );
    return GestureDetector(
      onTap: () {
        cubit.markRead(n.id);
        // إشعار الروشتة: يفتح الروشتة كاملة (الأدوية والتحاليل)
        if (n.kind == NotificationKind.prescription) {
          PatientPrescriptionView.open(n.data['prescriptionId']?.toString());
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF1B7A7E).withOpacity(0.3),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!n.isRead)
                  Container(
                    margin: const EdgeInsets.only(top: 6, left: 10),
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1B7A7E),
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  const SizedBox(width: 19),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.displayTitle,
                        style: const TextStyle(
                          color: Color(0xFF113F42),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: notificationSpans(
                              n.displayBody, n.highlights,
                              bold: bold),
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 12.5,
                            fontFamily: 'Cairo',
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        n.timeLabel(),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 11,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    n.isDone ? Icons.check_rounded : n.kind.icon,
                    color: const Color(0xFF1B7A7E),
                    size: 24,
                  ),
                ),
              ],
            ),
            if (n.actionLabel != null && !n.isDone) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () {
                          cubit.performAction(n.id);
                          // «موعد متاح» من قائمة الانتظار: افتح الحجز على نفس المعاد
                          if (n.kind == NotificationKind.slotAvailable) {
                            _openOfferedSlot(n);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B7A7E),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          n.actionLabel!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                  ),
                  // «رفض» على عرض الموعد: يلغي العرض ويحرر المعاد ويعرضه على
                  // اللي بعده في القائمة فورًا، من غير ما نستنى مهلة العرض.
                  if (n.kind == NotificationKind.slotAvailable) ...[
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 92,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => cubit.declineOffer(n.id),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFC02B2B)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.reject,
                          style: TextStyle(
                            color: Color(0xFFC02B2B),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ───────────────────── عرض الروشتة للمريض ─────────────────────

/// الروشتة كاملة للمريض (قراءة بس) بنفس شكل «معاينة الروشتة» اللي الدكتور
/// بيشوفها: هيدر «طبيبك» + اسم الدكتور والتخصص، المريض/السن/التاريخ/التشخيص،
/// ℞ والأدوية بجرعتها ومدتها وملاحظاتها، التحاليل والأشعة المطلوبة، تعليمات
/// الطبيب، وتوقيع الدكتور. البيانات من box الروشتات في Hive ('rx:<id>') اللي
/// بيملاه ClinicSyncService لما الروشتة توصل من Firestore.
class PatientPrescriptionView extends StatefulWidget {
  const PatientPrescriptionView({super.key, required this.prescriptionId});

  final String? prescriptionId;

  /// يفتح الروشتة بالـ id. لو لسه مش موصلة الجهاز بيظهر زرار «إعادة المحاولة».
  static void open(String? prescriptionId) =>
      Get.to(() => PatientPrescriptionView(prescriptionId: prescriptionId));

  /// قراءة الروشتة من Hive بالـ id (null لو لسه مش موصلة الجهاز).
  static PrescriptionModel? read(String? prescriptionId) {
    final id = prescriptionId?.trim() ?? '';
    if (id.isEmpty) return null;
    try {
      final raw = HiveService.box(HiveService.prescriptions).get('rx:$id');
      if (raw is Map) {
        return PrescriptionModel.fromMap(Map<String, dynamic>.from(raw));
      }
    } catch (_) {}
    return null;
  }

  @override
  State<PatientPrescriptionView> createState() =>
      _PatientPrescriptionViewState();
}

class _PatientPrescriptionViewState extends State<PatientPrescriptionView> {
  static const _teal = Color(0xFF1B7A7E);
  static const _dark = Color(0xFF113F42);
  static const _muted = Color(0xFF5C7B7D);
  static const _line = Color(0xFFD5E8E8);

  static const _body =
      TextStyle(color: _dark, fontSize: 14, fontFamily: 'Cairo', height: 1.5);
  static const _bodyBold = TextStyle(
      color: _dark,
      fontSize: 14.5,
      fontWeight: FontWeight.bold,
      fontFamily: 'Cairo',
      height: 1.5);
  static const _caption = TextStyle(
      color: _muted, fontSize: 12.5, fontFamily: 'Cairo', height: 1.4);
  static const _h3 = TextStyle(
      color: _dark,
      fontSize: 16,
      fontWeight: FontWeight.bold,
      fontFamily: 'Cairo');
  static const _h3teal = TextStyle(
      color: _teal,
      fontSize: 15,
      fontWeight: FontWeight.bold,
      fontFamily: 'Cairo');

  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر'
  ];

  PrescriptionModel? _rx;

  @override
  void initState() {
    super.initState();
    _rx = PatientPrescriptionView.read(widget.prescriptionId);
  }

  /// إعادة المحاولة: بنقرا من Hive تاني — لو المزامنة وصلت الروشتة في اللحظة
  /// دي بتظهر على طول بدل ما يقفل الشاشة ويفتحها.
  void _retry() {
    final rx = PatientPrescriptionView.read(widget.prescriptionId);
    setState(() => _rx = rx);
  }

  @override
  Widget build(BuildContext context) {
    final r = _rx;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F8F8),
        appBar: AppBar(
          backgroundColor: _teal,
          foregroundColor: Colors.white,
          title: Text(AppLocalizations.of(context)!.ePrescription,
              style:
                  TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Get.back(),
          ),
        ),
        body: r == null ? _missing() : _content(r),
      ),
    );
  }

  // ── الحالة الفاضية: زرار إعادة المحاولة ──
  Widget _missing() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mark_email_unread_outlined,
                  size: 44, color: _teal),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)!.thePrescriptionIsNotAvailable,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontFamily: 'Cairo',
                    color: _dark,
                    fontSize: 13.5,
                    height: 1.6),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _retry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(AppLocalizations.of(context)!.retry,
                    style: TextStyle(
                        fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      );

  // ── الروشتة: نسخة قراءة من تصميم معاينة الدكتور ──
  Widget _content(PrescriptionModel r) {
    final meds = r.namedMedicines;
    final tests = r.selectedTests;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // هيدر: اسم الدكتور والتخصص + «طبيبك»
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.doctorName, style: _h3),
                      if (r.doctorTitle.trim().isNotEmpty)
                        Text(r.doctorTitle, style: _caption),
                    ],
                  ),
                ),
                Text(AppLocalizations.of(context)!.appName,
                    style: TextStyle(
                        color: _teal,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo')),
              ],
            ),
            const SizedBox(height: 10),
            Container(height: 2, color: _teal),
            const SizedBox(height: 14),

            _info(AppLocalizations.of(context)!.patient, r.patientName),
            _info(AppLocalizations.of(context)!.age2, r.ageLabel),
            _info(AppLocalizations.of(context)!.date, r.dateLabel),
            if (r.diagnosis.trim().isNotEmpty)
              _info(AppLocalizations.of(context)!.diagnosis2, r.diagnosis),

            const SizedBox(height: 18),
            const Text('℞',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                    color: _teal,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo')),

            if (meds.isEmpty)
              Text(AppLocalizations.of(context)!.noMedicinesWereAdded,
                  style: _caption)
            else
              for (var i = 0; i < meds.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${i + 1}. ${meds[i].name}', style: _bodyBold),
                      Text(
                        '${meds[i].frequency} · ${meds[i].durationLabel} · ${meds[i].meal}',
                        style: _caption,
                      ),
                      if (meds[i].notes.trim().isNotEmpty)
                        Text(AppLocalizations.of(context)!.note(meds[i].notes),
                            style: _caption),
                    ],
                  ),
                ),

            if (tests.isNotEmpty) ...[
              const Divider(color: _line, height: 24),
              Text(AppLocalizations.of(context)!.requiredTestsAndScans,
                  style: _h3teal),
              for (final t in tests)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('• ${t.label}', style: _body),
                ),
            ],

            if (r.advice.trim().isNotEmpty) ...[
              const Divider(color: _line, height: 24),
              Text(AppLocalizations.of(context)!.doctorSInstructions,
                  style: _h3teal),
              const SizedBox(height: 4),
              Text(r.advice, style: _body),
            ],

            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${r.doctorName}\n${r.doctorTitle}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: _teal,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    height: 1.5),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              r.sentAt == null
                  ? AppLocalizations.of(context)!.ePrescription2
                  : _sentLabel(r.sentAt!),
              style: _caption,
            ),
          ],
        ),
      ),
    );
  }

  /// سطر «التاريخ: ...» بنفس تنسيق المعاينة (العنوان رمادي والقيمة غامق).
  Widget _info(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: RichText(
          text: TextSpan(
            style: _body,
            children: [
              TextSpan(
                text: '$label: ',
                style: const TextStyle(
                    color: _muted,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Cairo'),
              ),
              TextSpan(
                  text: value,
                  style: const TextStyle(
                      color: _dark, fontSize: 13.5, fontFamily: 'Cairo')),
            ],
          ),
        ),
      );

  /// «تم الإرسال: 04 ديسمبر 2026».
  String _sentLabel(DateTime d) =>
      '${LocaleCubit.strings.sentOn}: ${d.day.toString().padLeft(2, '0')} ${LocaleCubit.dv(_months[d.month - 1])} ${d.year}';
}
