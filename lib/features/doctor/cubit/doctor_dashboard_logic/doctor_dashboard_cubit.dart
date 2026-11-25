import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/doctor/models/doctor_dashboard/doctor_dashboard_model.dart';

part 'doctor_dashboard_state.dart';

/// منطق شاشة لوحة تحكم الدكتور (DoctorDashboardScreen).
///
/// بيعرض الكاش من Hive فورًا (لو موجود) ثم يحدّث من [fetchDashboard].
/// حاليًا [fetchDashboard] بيرجّع بيانات تجريبية؛ بدّليه بنداء DioClient لما
/// الـ API يتوصل.
class DoctorDashboardCubit extends Cubit<DoctorDashboardState> {
  DoctorDashboardCubit({
    Future<DoctorDashboardModel> Function()? fetchDashboard,
  })  : _fetchDashboard =
            fetchDashboard ?? (() async => DoctorDashboardModel.demo()),
        super(const DoctorDashboardState());

  final Future<DoctorDashboardModel> Function() _fetchDashboard;
  static const _key = 'current';
  Box get _box => HiveService.box(HiveService.doctorDashboard);

  Future<void> load() async {
    final cached = _readCache();
    emit(cached == null
        ? const DoctorDashboardState()
        : DoctorDashboardState(
            status: DoctorDashboardStatus.loaded,
            dashboard: cached,
            isRefreshing: true,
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
      ));
      await _persist(merged);
    } catch (_) {
      if (cached != null) {
        // عندنا كاش: نكمّل بيه ونوقف مؤشر التحديث.
        emit(state.copyWith(isRefreshing: false));
      } else {
        emit(const DoctorDashboardState(
          status: DoctorDashboardStatus.failure,
          errorMessage: 'تعذّر تحميل لوحة التحكم',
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

  DoctorDashboardModel? _readCache() {
    try {
      final m = _box.get(_key) as Map?;
      return m == null ? null : DoctorDashboardModel.fromMap(m);
    } catch (_) {
      return null; // بيانات تالفة: نتجاهلها
    }
  }

  Future<void> _persist(DoctorDashboardModel d) => _box.put(_key, d.toMap());
}
