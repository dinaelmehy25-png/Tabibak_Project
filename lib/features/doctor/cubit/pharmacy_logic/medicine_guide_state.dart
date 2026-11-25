part of 'medicine_guide_cubit.dart';

enum MedicineGuideStatus { idle, loading, loaded, failure }

class MedicineGuideState extends Equatable {
  const MedicineGuideState({
    this.query = '',
    this.category = DrugCategory.all,
    this.status = MedicineGuideStatus.idle,
    this.results = const [],
    this.limit = MedicineGuideCubit.pageSize,
    this.picked = const [],
    this.confirmed = false,
    this.alternativesOf,
    this.alternatives = const [],
    this.alternativesLoading = false,
    this.errorMessage,
  });

  final String query;
  final DrugCategory category;
  final MedicineGuideStatus status;
  final List<DrugModel> results;
  final int limit;

  /// الأدوية المضافة للروشتة (بترتيب الإضافة).
  final List<DrugModel> picked;

  /// شاشة "تمت إضافة ... أدوية للروشتة".
  final bool confirmed;

  /// الدواء اللي بنعرض بدايله (null = الشيت مقفول).
  final DrugModel? alternativesOf;
  final List<DrugModel> alternatives;
  final bool alternativesLoading;
  final String? errorMessage;

  /// مفيش بحث ولا فلتر: نعرض رسالة "ابدئي البحث".
  bool get showPrompt => query.trim().isEmpty && category == DrugCategory.all;

  bool get hasMore =>
      status == MedicineGuideStatus.loaded && results.length >= limit;

  bool isPicked(String id) => picked.any((d) => d.id == id);

  MedicineGuideState copyWith({
    String? query,
    DrugCategory? category,
    MedicineGuideStatus? status,
    List<DrugModel>? results,
    int? limit,
    List<DrugModel>? picked,
    bool? confirmed,
    DrugModel? alternativesOf,
    bool clearAlternatives = false,
    List<DrugModel>? alternatives,
    bool? alternativesLoading,
    String? errorMessage,
  }) =>
      MedicineGuideState(
        query: query ?? this.query,
        category: category ?? this.category,
        status: status ?? this.status,
        results: results ?? this.results,
        limit: limit ?? this.limit,
        picked: picked ?? this.picked,
        confirmed: confirmed ?? this.confirmed,
        alternativesOf:
            clearAlternatives ? null : (alternativesOf ?? this.alternativesOf),
        alternatives:
            clearAlternatives ? const [] : (alternatives ?? this.alternatives),
        alternativesLoading: clearAlternatives
            ? false
            : (alternativesLoading ?? this.alternativesLoading),
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        query,
        category,
        status,
        results,
        limit,
        picked,
        confirmed,
        alternativesOf,
        alternatives,
        alternativesLoading,
        errorMessage,
      ];
}
