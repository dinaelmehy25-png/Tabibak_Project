import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/doctor/models/manage_assistants/clinic_assistants_model.dart';


part 'clinic_assistants_state.dart';

/// منطق شاشة إدارة مساعدي العيادة (ClinicAssistantsScreen).
///
/// `load()` بتستخدم الكاش من Hive لو موجود، وإلا بتجيب [fetchAssistants]
/// (حاليًا بيانات تجريبية؛ بدّليها بنداء DioClient لما الـ API يتوصل).
/// `refresh()` بتجيب من الـ API وتستبدل المحلي.
class ClinicAssistantsCubit extends Cubit<ClinicAssistantsState> {
  ClinicAssistantsCubit({
    Future<ClinicAssistantsModel> Function()? fetchAssistants,
    DateTime Function()? clock,
    Random? random,
  })  : _fetch = fetchAssistants ??
            (() async => ClinicAssistantsModel.demo(
                now: (clock ?? DateTime.now)())),
        _now = clock ?? DateTime.now,
        _random = random,
        super(const ClinicAssistantsState());

  final Future<ClinicAssistantsModel> Function() _fetch;
  static const _key = 'current';
  Box get _box => HiveService.box(HiveService.clinicAssistants);
  final DateTime Function() _now;
  final Random? _random;
  Timer? _timer;

  Future<void> load({bool forceRefresh = false}) async {
    emit(const ClinicAssistantsState());
    try {
      final cached = forceRefresh ? null : _readCache();
      final data = cached ?? await _fetch();
      emit(ClinicAssistantsState(
        status: ClinicAssistantsStatus.loaded,
        data: data,
        secondsLeft: data.invite.secondsLeft(_now()),
      ));
      if (cached == null) await _persist();
      _startTimer();
    } catch (_) {
      emit(const ClinicAssistantsState(
        status: ClinicAssistantsStatus.failure,
        errorMessage: 'تعذّر تحميل بيانات المساعدين',
      ));
    }
  }

  Future<void> refresh() => load(forceRefresh: true);

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final d = state.data;
    if (d == null) return;
    final left = d.invite.secondsLeft(_now());
    if (left != state.secondsLeft) emit(state.copyWith(secondsLeft: left));
  }

  /// توليد رمز جديد (القديم بيبطل).
  void regenerateCode() {
    final d = state.data;
    if (d == null) return;
    final invite = InviteCodeModel.generate(_now(), random: _random);
    emit(state.copyWith(
      data: d.copyWith(invite: invite),
      secondsLeft: invite.secondsLeft(_now()),
      message: 'تم توليد رمز جديد، والرمز السابق لم يعد صالحاً',
    ));
    _persist();
  }

  /// رسالة Toast عامة (مثلاً بعد نسخ الرمز).
  void notify(String message) => emit(state.copyWith(message: message));

  /// تفعيل / إيقاف صلاحيات مساعد.
  void toggleAssistant(String id) {
    final d = state.data;
    if (d == null) return;
    final target = d.assistants.where((a) => a.id == id).firstOrNull;
    if (target == null) return;
    final updated = target.copyWith(enabled: !target.enabled);
    emit(state.copyWith(
      data: d.copyWith(
        assistants: [for (final a in d.assistants) a.id == id ? updated : a],
      ),
      message: updated.enabled
          ? 'تم تفعيل صلاحيات ${updated.name}'
          : 'تم إيقاف صلاحيات ${updated.name}',
    ));
    _persist();
  }

  /// إظهار تأكيد سحب الوصول لمساعد.
  void askRevoke(String id) => emit(state.copyWith(confirmingRevokeId: id));

  void cancelRevoke() => emit(state.copyWith(clearConfirming: true));

  /// تأكيد سحب الوصول (بيشيل المساعد).
  void revokeAssistant(String id) {
    final d = state.data;
    if (d == null) return;
    final target = d.assistants.where((a) => a.id == id).firstOrNull;
    if (target == null) return;
    emit(state.copyWith(
      data: d.copyWith(
        assistants: d.assistants.where((a) => a.id != id).toList(),
      ),
      clearConfirming: true,
      message: 'تم سحب وصول ${target.name}',
    ));
    _persist();
  }

  ClinicAssistantsModel? _readCache() {
    try {
      final m = _box.get(_key) as Map?;
      return m == null ? null : ClinicAssistantsModel.fromMap(m);
    } catch (_) {
      return null; // بيانات تالفة: نتجاهلها
    }
  }

  Future<void> _persist() async {
    final d = state.data;
    if (d != null) await _box.put(_key, d.toMap());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
