import 'dart:async';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/doctor/models/doctor_dashboard/doctor_dashboard_model.dart';
import 'package:tabibak/features/doctor/models/edit_doctor_profile/doctor_profile_model.dart';

part 'doctor_dashboard_state.dart';

/// منطق شاشة لوحة تحكم الدكتور (DoctorDashboardScreen).
///
/// بيعرض الكاش من Hive فورًا (لو موجود) ثم يحدّث من [fetchDashboard].
/// حاليًا [fetchDashboard] بيرجّع بيانات تجريبية؛ بدّليه بنداء DioClient لما
/// الـ API يتوصل.
///
/// كمان بيقرأ اسم الدكتور وتخصصه وصورته من بروفايله المحفوظ، ويتحدث لوحده
/// أول ما الدكتور يحفظ تعديلات من شاشة تعديل البروفايل.
class DoctorDashboardCubit extends Cubit<DoctorDashboardState> {
  DoctorDashboardCubit({
    Future<DoctorDashboardModel> Function()? fetchDashboard,
  })  : _fetchDashboard =
            fetchDashboard ?? (() async => DoctorDashboardModel.demo()),
        super(const DoctorDashboardState());

  final Future<DoctorDashboardModel> Function() _fetchDashboard;
  static const _key = 'current';
  static const _profileKey = 'profile:me';
  static const _photoKey = 'photo:me';
  Box get _box => HiveService.box(HiveService.doctorDashboard);
  Box get _doctors => HiveService.box(HiveService.doctors);

  StreamSubscription<BoxEvent>? _profileSub;

  Future<void> load() async {
    _watchProfile();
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
      // حالة العيادة اللي الدكتور ظبطها محليًا بتفضل، لحد ما الـ API يبقى
      // هو المصدر الأساسي ليها.
      final merged = cached == null
          ? fresh
          : fresh.copyWith(clinicOpen: cached.clinicOpen);
      emit(DoctorDashboardState(
        status: DoctorDashboardStatus.loaded,
        dashboard: merged,
        profile: state.profile,
        photo: state.photo,
      ));
      await _persist(merged);
    } catch (_) {
      if (cached != null) {
        // عندنا كاش: نكمّل بيه ونوقف مؤشر التحديث.
        emit(state.copyWith(isRefreshing: false));
      } else {
        emit(DoctorDashboardState(
          status: DoctorDashboardStatus.failure,
          errorMessage: 'تعذّر تحميل لوحة التحكم',
          profile: state.profile,
          photo: state.photo,
        ));
      }
    }
  }

  /// سحب للتحديث.
  Future<void> refresh() => load();

  /// فتح/غلق العيادة (بيتحفظ في Hive).
  Future<void> setClinicOpen(bool isOpen) async {
    final d = state.dashboard;
    if (d == null || d.clinicOpen == isOpen) return;
    final updated = d.copyWith(clinicOpen: isOpen);
    emit(state.copyWith(
      dashboard: updated,
      message: isOpen ? 'تم فتح العيادة للحجوزات' : 'تم إغلاق الحجوزات الجديدة',
    ));
    await _persist(updated);
  }

  // ── Doctor profile (saved by the edit-profile screen) ───────────────────
  void _watchProfile() {
    _profileSub ??= _doctors.watch().listen((event) {
      if (event.key == _profileKey || event.key == _photoKey) _syncProfile();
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
    return super.close();
  }
}