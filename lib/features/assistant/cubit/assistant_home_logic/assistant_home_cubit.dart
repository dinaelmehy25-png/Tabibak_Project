      import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/features/patient/models/published_doctors_model.dart';

import '../../../../core/storage/hive_service.dart';
import '../../../notifications/cubit/notifications_cubit.dart';
import '../../models/assistant_profile_model.dart';
import '../../models/queue_control_model.dart';
import '../../models/assistant_home_model.dart';
import '../../../../core/localization/locale_cubit.dart';

part 'assistant_home_state.dart';

/// لوحة المساعد: بتقرا طابور اليوم والتنبيهات من Hive، وبتسمع على أي تغيير
/// فيهم (من أي شاشة أو جهاز تاني عن طريق ClinicSyncService) فتتحدث لوحدها.
class AssistantHomeCubit extends Cubit<AssistantHomeState> {
  AssistantHomeCubit() : super(const AssistantHomeInitial());

  /// قناة إشعارات المساعدة = نفس القناة اللي شاشة الإشعارات بتقراها:
  /// 'doctor:<uid بتاع دكتورها>' لو مربوطة، وإلا 'assistant:<uid>'.
  /// قبل كده كانت 'assistant:me' الثابتة، ودي قناة مبيتكتبش فيها حاجة،
  /// فالبادج كان دايمًا صفر.
  static String get _owner {
    final docId = HiveService.assistantDoctorId?.trim() ?? '';
    if (docId.isNotEmpty) return 'doctor:$docId';
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return uid.isEmpty ? 'assistant:me' : 'assistant:$uid';
  }

  StreamSubscription<dynamic>? _queueSub;
  StreamSubscription<dynamic>? _notificationsSub;
  StreamSubscription<dynamic>? _waitlistSub;
  StreamSubscription<dynamic>? _sessionSub;
  Timer? _clock;
  bool _waitlistExpanded = false;

  /// المساعدة مرتبطة بدكتور واحد (من دعوة التسجيل) — إحصائيات الهوم
  /// بتاعتها هي طابور دكتورها بس. مفيش ربط ← الطابور المشترك زي زمان.
  static String get _doctorKey {
    final id = HiveService.assistantDoctorId?.trim() ?? '';
    return id.isNotEmpty ? id : 'clinic';
  }

  /// السعة اليومية = عدد الكشف اليومي اللي الدكتور ظبطه (maxPatientsPerDay)
  /// من دوكيومنت الدكتور المنشور اللي بيوصل الجهاز من Firestore. الرقم ده
  /// بيمشي مع نشر الجدول، فمش مستني الدكتور يفتح لوحته. لو مفيش دوكيومنت أو
  /// الرقم صفر، بنستخدم سعة دوكيومنت الطابور زي ما هي.
  static int _doctorDailyCapacity(int fallback) {
    final docId = HiveService.assistantDoctorId?.trim() ?? '';
    if (docId.isEmpty) return fallback;
    final key = ClinicSyncService.queueDoctorKey(docId);
    for (final d in PublishedDoctorsModel.docs()) {
      if (ClinicSyncService.queueDoctorKey(d['id']?.toString()) == key) {
        final v = (d['maxPatientsPerDay'] as num?)?.toInt() ?? 0;
        if (v > 0) return v;
      }
    }
    return fallback;
  }

  Future<void> load() async {
    emit(const AssistantHomeLoading());
    try {
      // طابور فاضي لليوم لو لسه مفيش (بيتزامن مع Firestore من save)
      if (QueueControlModel.load(doctorKey: _doctorKey) == null) {
        await QueueControlModel.emptyToday(doctorKey: _doctorKey).save();
      }
      _refresh();
      _queueSub ??= HiveService.box(HiveService.queue).watch().listen((_) => _refresh());
      _notificationsSub ??=
          HiveService.box(HiveService.notifications).watch().listen((_) => _refresh());
      _waitlistSub ??=
          HiveService.box(HiveService.appointments).watch(key: 'smart_waitlist').listen((_) => _refresh());
      // الاسم والصورة بيتغيروا من شاشة الملف الشخصي، فنسمع على الـ session
      _sessionSub ??= HiveService.box(HiveService.session).watch().listen((_) => _refresh());
      // فحص عروض قائمة الانتظار المنتهية: مرة عند الفتح + كل دقيقة وهو
      // مفتوح. وقت الانتهاء متخزن وبيتزامن على Firestore، فأي جهاز مفتوح
      // يقدر ينقل العرض للي بعده حتى لو اللي بعته قفل تطبيقه
      unawaited(NotificationsCubit.resumeExpiredOffers());
      _clock ??= Timer.periodic(const Duration(minutes: 1), (_) {
        _refresh();
        unawaited(NotificationsCubit.resumeExpiredOffers());
      });
    } catch (_) {
      emit(AssistantHomeFailure(LocaleCubit.strings.couldNotLoadTodayS));
    }
  }

  void _refresh() {
    final queue = QueueControlModel.load(doctorKey: _doctorKey);
    if (isClosed || queue == null) return;
    // التنبيهات الغير مقروءة: كل تنبيه Map فيه مفتاح unread
    final unread = NotificationsCubit.unreadCountOf(_owner);
    emit(AssistantHomeLoaded(
      // السعة اليومية من عدد كشف الدكتور (مش 20 الثابتة اللي في دوكيومنت
      // الطابور لحد ما حد يكتبها).
      queue: queue.withCapacity(_doctorDailyCapacity(queue.capacity)),
      assistantName: HiveService.userName ?? LocaleCubit.strings.assistant,
      clinicName: HiveService.clinicName ?? 'العيادة',
      unreadNotifications: unread,
      waitlist: WaitlistEntryModel.loadAll(),
      waitlistExpanded: _waitlistExpanded,
      avatarPath: AssistantProfileModel.validAvatar(
          HiveService.box(HiveService.session).get('assistant_avatar') as String?),
      now: DateTime.now(),
    ));
  }

  /// «عرض الكل» / «عرض أقل» في القائمة الذكية.
  void toggleWaitlist() {
    _waitlistExpanded = !_waitlistExpanded;
    _refresh();
  }

  /// فتح/إغلاق العيادة.
  Future<void> setClinicOpen(bool open) async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return;
    await q.setClinicOpen(open).save(); // الـ watch بيحدّث الشاشة
  }

  /// يخلّص المريض الحالي ويدخّل التالي. بيرجّع رسالة للمستخدم.
  Future<String> advance() async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return LocaleCubit.strings.couldNotLoadTheQueue;
    if (!q.clinicOpen) return LocaleCubit.strings.theClinicIsClosed;
    final next = q.next;
    if (next == null) return LocaleCubit.strings.noPatientsWaiting;
    await q.advance().save();
    return LocaleCubit.strings.patientEnteredTheClinic(next.number);
  }

  @override
  Future<void> close() {
    _queueSub?.cancel();
    _notificationsSub?.cancel();
    _waitlistSub?.cancel();
    _sessionSub?.cancel();
    _clock?.cancel();
    return super.close();
  }
}
