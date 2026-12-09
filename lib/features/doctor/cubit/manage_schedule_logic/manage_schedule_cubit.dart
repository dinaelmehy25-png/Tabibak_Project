import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/storage/hive_service.dart';
import '../../models/doctor_publish_model.dart';
import '../../models/manage_schedule/schedule_model.dart';
import '../../../../core/localization/locale_cubit.dart';

part 'manage_schedule_state.dart';

/// Logic of the "manage schedule" screen.
/// Data lives in Hive: box `HiveService.doctors`, key `schedule:<doctorId>`.
class ManageScheduleCubit extends Cubit<ManageScheduleState> {
  ManageScheduleCubit() : super(const ManageScheduleState());

  String _doctorId = 'me';

  Box get _box => HiveService.box(HiveService.doctors);
  String get _key => 'schedule:$_doctorId';

  // ── Load ────────────────────────────────────────────────────────────────
  Future<void> load(String doctorId) async {
    // 'me' (الافتراضي القديم) بقت تعني uid بتاع الدكتور المسجل دخوله.
    _doctorId = doctorId == 'me'
        ? (FirebaseAuth.instance.currentUser?.uid ?? 'me')
        : doctorId;
    emit(state.copyWith(status: ScheduleStatus.loading));
    try {
      if (!_box.containsKey(_key)) {
        // جهاز جديد: نحاول نسحب الجدول المنشور من Firestore الأول.
        await DoctorPublishModel.pull();
      }
      if (!_box.containsKey(_key)) {
        await _box.put(_key, ScheduleModel.defaults().toMap());
      }
      final schedule = ScheduleModel.fromMap(
          Map<String, dynamic>.from(_box.get(_key) as Map));
      emit(state.copyWith(
          status: ScheduleStatus.ready, saved: schedule, draft: schedule));
    } catch (_) {
      _say(LocaleCubit.strings.couldNotLoadTheSchedule, status: ScheduleStatus.failure);
    }
  }

  // ── Editing (all of these only change the draft until [save]) ──────────
  void _edit(ScheduleModel Function(ScheduleModel s) update) {
    final draft = state.draft;
    if (draft == null) return;
    emit(state.copyWith(draft: update(draft)));
  }

  void _editDay(String key, WorkDayModel Function(WorkDayModel d) update) =>
      _edit((s) => s.copyWith(
          days: [for (final d in s.days) d.key == key ? update(d) : d]));

  void setDuration(int minutes) => _edit((s) => s.copyWith(duration: minutes));

  void setMaxPatients(int value) {
    final v = value < ScheduleModel.minPatients
        ? ScheduleModel.minPatients
        : (value > ScheduleModel.maxPatientsLimit
            ? ScheduleModel.maxPatientsLimit
            : value);
    _edit((s) => s.copyWith(maxPatients: v));
  }

  void setEmergencyClosed(bool closed) =>
      _edit((s) => s.copyWith(emergencyClosed: closed));

  void toggleDay(String key, bool open) =>
      _editDay(key, (d) => d.copyWith(open: open));

  void setStart(String key, int minutes) =>
      _editDay(key, (d) => d.copyWith(start: minutes));

  void setEnd(String key, int minutes) =>
      _editDay(key, (d) => d.copyWith(end: minutes));

  /// Copy the hours of [key] to every open day.
  void applyToOpen(String key) {
    final draft = state.draft;
    if (draft == null) return;
    final source = draft.days.firstWhere((d) => d.key == key);
    _edit((s) => s.copyWith(days: [
          for (final d in s.days)
            d.open ? d.copyWith(start: source.start, end: source.end) : d,
        ]));
    _say(LocaleCubit.strings.hoursAppliedToAllOpen(source.name));
  }

  /// Returns false when the date already exists.
  bool addVacation(String title, DateTime date) {
    final draft = state.draft;
    if (draft == null) return false;
    if (draft.vacations.any((v) => v.sameDay(date))) {
      _say(LocaleCubit.strings.thisDateIsAlreadyAdded);
      return false;
    }
    final clean = title.trim();
    final vacation = VacationModel(
      id: draft.nextVacationId,
      title: clean.isEmpty ? 'إجازة' : clean,
      date: DateTime(date.year, date.month, date.day),
    );
    final list = [...draft.vacations, vacation]
      ..sort((a, b) => a.date.compareTo(b.date));
    emit(state.copyWith(
        draft: draft.copyWith(
            vacations: list, nextVacationId: draft.nextVacationId + 1)));
    _say(LocaleCubit.strings.dayOffAdded);
    return true;
  }

  void removeVacation(int id) => _edit((s) => s.copyWith(
      vacations: s.vacations.where((v) => v.id != id).toList()));

  /// Back to the default hours/settings (vacations are kept).
  void reset() {
    final draft = state.draft;
    if (draft == null) return;
    emit(state.copyWith(
        draft: ScheduleModel.defaults(
            vacations: draft.vacations, nextVacationId: draft.nextVacationId)));
    _say(LocaleCubit.strings.defaultSettingsRestored);
  }

  // ── Save ────────────────────────────────────────────────────────────────
  Future<void> save() async {
    final draft = state.draft;
    if (draft == null || state.saving) return;
    if (draft.errors > 0) {
      _say(LocaleCubit.strings.checkTheHighlightedFieldsBefore);
      return;
    }
    emit(state.copyWith(saving: true));
    try {
      await _box.put(_key, draft.toMap());
      emit(state.copyWith(saved: draft, saving: false));
      _say(LocaleCubit.strings.workScheduleSavedAndUpdated, success: true);
      // نشر الجدول الجديد (أيام الشغل والمواعيد والإجازات) على Firestore
      // عشان شاشة الحجز عند المريض تعرض المواعيد الحقيقية. فشل النشر صامت.
      unawaited(DoctorPublishModel.publish());
    } catch (_) {
      emit(state.copyWith(saving: false));
      _say(LocaleCubit.strings.couldNotSaveTheSchedule);
    }
  }

  void _say(String text, {bool success = false, ScheduleStatus? status}) {
    emit(state.copyWith(
      status: status,
      message: text,
      messageSuccess: success,
      messageId: state.messageId + 1,
    ));
  }
}
