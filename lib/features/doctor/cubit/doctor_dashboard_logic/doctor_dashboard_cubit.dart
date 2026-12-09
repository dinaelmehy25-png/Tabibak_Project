import 'dart:async';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/assistant/models/queue_control_model.dart';
import 'package:tabibak/features/doctor/cubit/edit_doctor_profile_logic/edit_doctor_profile_cubit.dart';
import 'package:tabibak/features/doctor/models/doctor_dashboard/doctor_dashboard_model.dart';
import 'package:tabibak/features/doctor/models/doctor_publish_model.dart';
import 'package:tabibak/features/doctor/models/edit_doctor_profile/doctor_profile_model.dart';
import 'package:tabibak/features/doctor/models/manage_schedule/schedule_model.dart';
import '../../../../core/localization/locale_cubit.dart';

part 'doctor_dashboard_state.dart';

/// منطق شاشة لوحة تحكم الدكتور (DoctorDashboardScreen).
///
/// بيعرض الكاش من Hive فورًا (لو موجود) ثم يبني اللوحة من طابور اليوم الحقيقي
/// (المشترك على Firestore عن طريق ClinicSyncService): عدد الحالات والتحصيل
/// وحالة فتح العيادة بتتحدث لحظيًا أول ما الطابور يتغير من أي جهاز.
/// [fetchDashboard] لسه قابل للحقن (للاختبارات)، لكن الافتراضي بقى الطابور
/// الحقيقي مش الديمو.
///
/// كمان بيقرأ اسم الدكتور وتخصصه وصورته من بروفايله المحفوظ، ويتحدث لوحده
/// أول ما الدكتور يحفظ تعديلات من شاشة تعديل البروفايل.
class DoctorDashboardCubit extends Cubit<DoctorDashboardState> {
  DoctorDashboardCubit({
    Future<DoctorDashboardModel> Function()? fetchDashboard,
  })  : _fetchDashboard = fetchDashboard ?? _fetchFromQueue,
        super(const DoctorDashboardState());

  final Future<DoctorDashboardModel> Function() _fetchDashboard;
  static const _key = 'current';
  // مفاتيح البروفايل والصورة والجدول بقت لكل دكتور (uid)، مش مفتاح واحد
  // 'me' لكل الحسابات — نفس المفاتيح اللي DoctorPublishModel بتستخدمها.
  static String get _profileKey => 'profile:${DoctorPublishModel.doctorKey}';
  static String get _photoKey => 'photo:${DoctorPublishModel.doctorKey}';
  static String get _scheduleKey => 'schedule:${DoctorPublishModel.doctorKey}';
  Box get _box => HiveService.box(HiveService.doctorDashboard);
  Box get _doctors => HiveService.box(HiveService.doctors);
  Box get _queueBox => HiveService.box(HiveService.queue);

  StreamSubscription<BoxEvent>? _profileSub;
  StreamSubscription<BoxEvent>? _queueSub;

  /// بناء اللوحة من طابور اليوم + البروفايل + الجدول (كلهم من Hive)،
  /// وإجمالي الأسبوع من Firestore (فشله صامت ويرجّع 0).
  static Future<DoctorDashboardModel> _fetchFromQueue() async {
    EditDoctorProfileCubit.syncWithCurrentUser(DoctorPublishModel.doctorKey);
    final doctors = HiveService.box(HiveService.doctors);

    DoctorProfileModel? profile;
    final rawProfile = doctors.get(_profileKey);
    if (rawProfile is Map) {
      try {
        profile = DoctorProfileModel.fromMap(
            Map<String, dynamic>.from(rawProfile));
      } catch (_) {
        profile = null;
      }
    }

    ScheduleModel? schedule;
    final rawSchedule = doctors.get(_scheduleKey);
    if (rawSchedule is Map) {
      try {
        schedule =
            ScheduleModel.fromMap(Map<String, dynamic>.from(rawSchedule));
      } catch (_) {
        schedule = null;
      }
    }

    // طابور الدكتور ده بس (كل دكتور ليه دوكيومنت طابور لوحده في اليوم).
    // السعة اليومية = عدد الكشف اليومي اللي الدكتور ظبطه في الجدول
    // (25 مثلاً)، مش 20 ثابتة. المساعد والمريض بيقروا نفس الرقم من دوكيومنت
    // الطابور، فأي تغيير بيتكتب هنا وبيوصل لهم.
    final dailyCapacity = schedule?.maxPatients ?? 0;
    var queue = QueueControlModel.load(doctorKey: DoctorPublishModel.doctorKey) ??
        QueueControlModel(
          doctorKey: DoctorPublishModel.doctorKey,
          clinicOpen: true,
          capacity: dailyCapacity > 0 ? dailyCapacity : 20,
          smartWaitlist: 0,
          current: null,
          next: null,
          waiting: const [],
          done: const [],
          absent: const [],
        );
    // طابور موجود بسعته القديمة (20) والدكتور غيّر عدده: بنحدّثها مرة واحدة.
    if (dailyCapacity > 0 && queue.capacity != dailyCapacity) {
      queue = queue.withCapacity(dailyCapacity);
      try {
        await queue.save();
      } catch (_) {
        // المزامنة هتتعاد مع أول حركة على الطابور
      }
    }

    int weekTotal = 0;
    try {
      // إجمالي كاش الأسبوع بتاع الدكتور ده بس.
      weekTotal = await ClinicSyncService.weekCashTotal(
              doctorKey: DoctorPublishModel.doctorKey) ??
          0;
    } catch (_) {
      weekTotal = 0;
    }

    return DoctorDashboardModel.fromQueue(
      queue,
      profile: profile,
      schedule: schedule,
      weekTotal: weekTotal,
    );
  }

  Future<void> load() async {
    EditDoctorProfileCubit.syncWithCurrentUser(DoctorPublishModel.doctorKey);
    _watchProfile();
    _watchQueue();
    _syncProfile();
    final cached = _readCache();
    emit(cached == null
        ? DoctorDashboardState(profile: state.profile, photo: state.photo)
        : DoctorDashboardState(
            status: DoctorDashboardStatus.loaded,
            dashboard: cached,
            isRefreshing: true,
            profile: state.profile,
            photo: state.photo,
          ));
    try {
      final fresh = await _fetchDashboard();
      // حالة العيادة مصدرها الطابور المشترك نفسه، فمفيش دمج مع الكاش هنا.
      emit(DoctorDashboardState(
        status: DoctorDashboardStatus.loaded,
        dashboard: fresh,
        profile: state.profile,
        photo: state.photo,
      ));
      await _persist(fresh);
    } catch (_) {
      if (cached != null) {
        // عندنا كاش: نكمّل بيه ونوقف مؤشر التحديث.
        emit(state.copyWith(isRefreshing: false));
      } else {
        emit(DoctorDashboardState(
          status: DoctorDashboardStatus.failure,
          errorMessage: LocaleCubit.strings.couldNotLoadTheDashboard,
          profile: state.profile,
          photo: state.photo,
        ));
      }
    }
  }

  /// سحب للتحديث.
  Future<void> refresh() => load();

  /// عدد الكشف اليومي من جدول الدكتور (0 لو لسه مفيش جدول محفوظ).
  static int _dailyCapacity() {
    try {
      final raw = HiveService.box(HiveService.doctors).get(_scheduleKey);
      if (raw is Map) {
        return ScheduleModel.fromMap(Map<String, dynamic>.from(raw)).maxPatients;
      }
    } catch (_) {}
    return 0;
  }

  /// فتح/غلق العيادة: بيتحفظ محليًا ويتكتب في دوكيومنت الطابور المشترك على
  /// Firestore، فالمساعد والمريض يشوفوا نفس الحالة لحظيًا.
  Future<void> setClinicOpen(bool isOpen) async {
    final d = state.dashboard;
    if (d == null || d.clinicOpen == isOpen) return;
    final updated = d.copyWith(clinicOpen: isOpen);
    emit(state.copyWith(
      dashboard: updated,
      message: isOpen ? LocaleCubit.strings.theClinicIsNowOpen : LocaleCubit.strings.newBookingsAreNowClosed,
    ));
    await _persist(updated);
    try {
      final q = QueueControlModel.load(doctorKey: DoctorPublishModel.doctorKey);
      final map = <String, dynamic>{
        if (q != null)
          ...q.toMap()
        else ...<String, dynamic>{
            'capacity': _dailyCapacity() > 0 ? _dailyCapacity() : 20,
            'smart_waitlist': 0,
            'current': null,
            'next': null,
            'waiting': const [],
            'done': const [],
            'absent': const [],
          },
        'doctorKey': DoctorPublishModel.doctorKey,
        'clinic_open': isOpen,
        'date': DateTime.now().toIso8601String().substring(0, 10),
      };
      await _queueBox.put(
          QueueControlModel.cacheKeyFor(DoctorPublishModel.doctorKey), map);
      await ClinicSyncService.pushQueueMap(map);
    } catch (_) {
      // فشل المزامنة: الحالة المحلية محفوظة، وأول تغيير جاي على الطابور
      // هيحملها لباقي الأجهزة.
    }
  }

  /// تحديث اللوحة لحظيًا أول ما طابور اليوم يتغير (من المساعد أو المريض أو
  /// مزامنة Firestore نفسها).
  void _watchQueue() {
    _queueSub ??= _queueBox
        .watch(key: QueueControlModel.cacheKeyFor(DoctorPublishModel.doctorKey))
        .listen((_) async {
      if (isClosed || state.status != DoctorDashboardStatus.loaded) return;
      try {
        final fresh = await _fetchDashboard();
        emit(state.copyWith(dashboard: fresh));
        await _persist(fresh);
      } catch (_) {
        // نسيب آخر نسخة معروضة
      }
    });
  }

  // ── Doctor profile (saved by the edit-profile screen) ───────────────────
  void _watchProfile() {
    _profileSub ??= _doctors.watch().listen((event) {
      if (event.key == _profileKey || event.key == _photoKey) _syncProfile();
      if (event.key == _scheduleKey) _refreshDashboard();
    });
  }

  void _syncProfile() {
    try {
      final raw = _doctors.get(_profileKey);
      final photo = _doctors.get(_photoKey);
      emit(state.copyWith(
        profile: raw is Map
            ? DoctorProfileModel.fromMap(Map<String, dynamic>.from(raw))
            : null,
        photo: photo is Uint8List ? photo : null,
        clearPhoto: photo is! Uint8List,
      ));
    } catch (_) {
      // بيانات تالفة: نكمّل بالقيم الافتراضية
    }
  }

  /// الجدول اتحفظ أو اتمسح: نعيد بناء اللوحة عشان ساعات اليوم تتحدث.
  Future<void> _refreshDashboard() async {
    if (isClosed || state.status != DoctorDashboardStatus.loaded) return;
    try {
      final fresh = await _fetchDashboard();
      emit(state.copyWith(dashboard: fresh));
      await _persist(fresh);
    } catch (_) {
      // نسيب آخر نسخة معروضة
    }
  }

  DoctorDashboardModel? _readCache() {
    try {
      final m = _box.get(_key) as Map?;
      return m == null ? null : DoctorDashboardModel.fromMap(m);
    } catch (_) {
      return null; // بيانات تالفة: نتجاهلها
    }
  }

  Future<void> _persist(DoctorDashboardModel d) => _box.put(_key, d.toMap());

  @override
  Future<void> close() {
    _profileSub?.cancel();
    _queueSub?.cancel();
    return super.close();
  }
}