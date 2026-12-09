import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/doctor/models/pharmacy/drug_model.dart';
import 'package:tabibak/features/doctor/models/pharmacy/drug_repository.dart';
import '../../../../core/localization/locale_cubit.dart';


part 'medicine_guide_state.dart';

/// منطق شاشة دليل الأدوية (MedicineGuideScreen): بحث + فلتر + بدائل +
/// اختيار أدوية الروشتة (بتتحفظ في Hive).
class MedicineGuideCubit extends Cubit<MedicineGuideState> {
  MedicineGuideCubit({
    required DrugRepository repository,
    this.debounce = const Duration(milliseconds: 300),
  })  : _repo = repository,
        super(const MedicineGuideState());

  static const pageSize = 40;

  final DrugRepository _repo;
  static const _key = 'picked';
  Box get _box => HiveService.box(HiveService.medicineGuide);
  final Duration debounce;

  Timer? _debounceTimer;
  int _searchSeq = 0;
  int _altSeq = 0;

  /// استرجاع الأدوية المختارة من Hive وتسخين الداتا في الخلفية.
  Future<void> init() async {
    try {
      final raw = _box.get(_key);
      final picked = raw is List
          ? raw.whereType<Map>().map(DrugModel.fromMap).toList()
          : <DrugModel>[];
      emit(state.copyWith(picked: picked));
    } catch (_) {/* بيانات تالفة: نبدأ فاضيين */}
    unawaited(_repo.warmUp().catchError((_) {}));
  }

  // ── البحث ───────────────────────────────────────────────────────────────
  void onQueryChanged(String query) {
    emit(state.copyWith(query: query, limit: pageSize));
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, _search);
  }

  void selectCategory(DrugCategory category) {
    if (category == state.category) return;
    _debounceTimer?.cancel();
    emit(state.copyWith(category: category, limit: pageSize));
    _search();
  }

  void loadMore() {
    if (!state.hasMore) return;
    emit(state.copyWith(limit: state.limit + pageSize));
    _search();
  }

  void retry() => _search();

  Future<void> _search() async {
    if (state.showPrompt) {
      _searchSeq++;
      emit(state.copyWith(status: MedicineGuideStatus.idle, results: const []));
      return;
    }
    final seq = ++_searchSeq;
    emit(state.copyWith(status: MedicineGuideStatus.loading));
    try {
      final results = await _repo.search(
        state.query,
        category: state.category,
        limit: state.limit,
      );
      if (isClosed || seq != _searchSeq) return; // نتيجة قديمة
      emit(state.copyWith(
        status: MedicineGuideStatus.loaded,
        results: results,
      ));
    } catch (_) {
      if (isClosed || seq != _searchSeq) return;
      emit(state.copyWith(
        status: MedicineGuideStatus.failure,
        errorMessage: LocaleCubit.strings.couldNotLoadTheMedicine,
      ));
    }
  }

  // ── البدائل ─────────────────────────────────────────────────────────────
  Future<void> openAlternatives(DrugModel drug) async {
    final seq = ++_altSeq;
    emit(state.copyWith(
      alternativesOf: drug,
      alternatives: const [],
      alternativesLoading: true,
    ));
    try {
      final alts = await _repo.alternativesFor(drug);
      if (isClosed || seq != _altSeq) return;
      emit(state.copyWith(alternatives: alts, alternativesLoading: false));
    } catch (_) {
      if (isClosed || seq != _altSeq) return;
      emit(state.copyWith(alternativesLoading: false));
    }
  }

  void closeAlternatives() {
    if (isClosed) return;
    _altSeq++;
    emit(state.copyWith(clearAlternatives: true));
  }

  // ── اختيار الأدوية للروشتة ───────────────────────────────────────────────
  void togglePicked(DrugModel drug) {
    final next = state.isPicked(drug.id)
        ? state.picked.where((d) => d.id != drug.id).toList()
        : [...state.picked, drug];
    emit(state.copyWith(picked: next));
    unawaited(_box.put(_key, next.map((d) => d.toMap()).toList()));
  }

  void clearPicked() {
    emit(state.copyWith(picked: const []));
    unawaited(_box.put(_key, <Map<String, dynamic>>[]));
  }

  void confirm() {
    if (state.picked.isEmpty) return;
    emit(state.copyWith(confirmed: true));
  }

  void backToGuide() => emit(state.copyWith(confirmed: false));

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
