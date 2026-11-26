import 'package:equatable/equatable.dart';

import '../../models/medical_record_model.dart';

enum MedicalRecordsStatus { loading, loaded, error }

/// Sort options of the saved documents list (same as the design).
enum RecordSort {
  newest('الأحدث أولاً'),
  oldest('الأقدم أولاً'),
  name('حسب الاسم');

  const RecordSort(this.label);
  final String label;
}

class MedicalRecordsState extends Equatable {
  const MedicalRecordsState({
    this.status = MedicalRecordsStatus.loading,
    this.records = const [],
    this.category, // null = الكل
    this.sort = RecordSort.newest,
    this.query = '',
    this.uploading = false,
    this.errorMessage,
  });

  final MedicalRecordsStatus status;
  final List<MedicalRecordModel> records;
  final RecordCategory? category;
  final RecordSort sort;
  final String query;

  /// true while a picked file is being saved ("جارٍ رفع الملف...").
  final bool uploading;
  final String? errorMessage;

  /// What the list shows: filtered by category + search, then sorted by date.
  List<MedicalRecordModel> get visible {
    final list = records
        .where((r) =>
            (category == null || r.category == category) &&
            (query.isEmpty || r.title.contains(query)))
        .toList();
    list.sort((a, b) => switch (sort) {
          RecordSort.newest => b.date.compareTo(a.date),
          RecordSort.oldest => a.date.compareTo(b.date),
          RecordSort.name => a.title.compareTo(b.title),
        });
    return list;
  }

  MedicalRecordsState copyWith({
    MedicalRecordsStatus? status,
    List<MedicalRecordModel>? records,
    RecordCategory? category,
    bool clearCategory = false,
    RecordSort? sort,
    String? query,
    bool? uploading,
    String? errorMessage,
  }) =>
      MedicalRecordsState(
        status: status ?? this.status,
        records: records ?? this.records,
        category: clearCategory ? null : (category ?? this.category),
        sort: sort ?? this.sort,
        query: query ?? this.query,
        uploading: uploading ?? this.uploading,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props =>
      [status, records, category, sort, query, uploading, errorMessage];
}
