import 'package:equatable/equatable.dart';

enum RecordCategory {
  labs('التحاليل الطبية', 'تحاليل طبية', '🧪'),
  imaging('الأشعة والتقارير', 'أشعة وتقارير', '🩻'),
  prescriptions('الروشتات السابقة', 'روشتات سابقة', '📄');

  const RecordCategory(this.chipLabel, this.label, this.emoji);

  /// Text on the filter chip.
  final String chipLabel;

  /// Text on the document card.
  final String label;
  final String emoji;
}

enum RecordFileType { pdf, image }

/// One saved medical document (lab result, X-ray, prescription...).
/// TODO(backend): add fromJson when the records endpoint contract is known.
class MedicalRecordModel extends Equatable {
  const MedicalRecordModel({
    required this.id,
    required this.title,
    required this.category,
    required this.fileType,
    required this.date,
    this.sharedWith,
    this.filePath,
    this.fileUrl,
  });

  final String id;
  final String title;
  final RecordCategory category;
  final RecordFileType fileType;
  final DateTime date;

  /// Doctor name the document was shared with, or null if not shared.
  final String? sharedWith;

  /// Where the file is saved on the phone, or null (fake data has no file).
  final String? filePath;

  /// رابط الملف على Cloudinary (بعد الرفع) عشان الدكتور يفتحه.
  final String? fileUrl;

  /// Copy of this record with some fields changed.
  /// Pass clearSharedWith: true to stop sharing (sets sharedWith to null).
  MedicalRecordModel copyWith({
    String? sharedWith,
    bool clearSharedWith = false,
    String? fileUrl,
  }) {
    return MedicalRecordModel(
      id: id,
      title: title,
      category: category,
      fileType: fileType,
      date: date,
      sharedWith: clearSharedWith ? null : (sharedWith ?? this.sharedWith),
      filePath: filePath,
      fileUrl: fileUrl ?? this.fileUrl,
    );
  }

  /// Used to save the record in Hive.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'fileType': fileType.name,
      'date': date.toIso8601String(),
      'sharedWith': sharedWith,
      'filePath': filePath,
      'fileUrl': fileUrl,
    };
  }

  factory MedicalRecordModel.fromMap(Map<String, dynamic> map) {
    return MedicalRecordModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      category: RecordCategory.values.byName(map['category'] ?? 'labs'),
      fileType: RecordFileType.values.byName(map['fileType'] ?? 'pdf'),
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      sharedWith: map['sharedWith'],
      filePath: map['filePath'],
      fileUrl: map['fileUrl'],
    );
  }

  @override
  List<Object?> get props =>
      [id, title, category, fileType, date, sharedWith, filePath, fileUrl];
}
