import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatter.dart';

/// Tab the document belongs to.
enum DocCategory { lab, rad, rx }

/// How the document is drawn in the viewer.
enum DocKind { lab, xray, rx }

/// One row of a lab report (e.g. HbA1c 7.2 %).
class LabRowModel extends Equatable {
  const LabRowModel({
    required this.test,
    required this.result,
    required this.unit,
    required this.ref,
    this.high = false,
  });

  final String test;
  final String result;
  final String unit;
  final String ref;
  final bool high;

  Map<String, dynamic> toMap() => {
        'test': test,
        'result': result,
        'unit': unit,
        'ref': ref,
        'high': high,
      };

  factory LabRowModel.fromMap(Map<String, dynamic> m) => LabRowModel(
        test: m['test'] as String,
        result: m['result'] as String,
        unit: m['unit'] as String,
        ref: m['ref'] as String,
        high: (m['high'] as bool?) ?? false,
      );

  @override
  List<Object?> get props => [test, result, unit, ref, high];
}

/// A lab report, X-ray or old prescription in the patient's medical record.
class MedicalDocumentModel extends Equatable {
  const MedicalDocumentModel({
    required this.id,
    required this.category,
    required this.icon,
    required this.title,
    required this.source,
    required this.date,
    required this.summary,
    required this.kind,
    this.rows = const [],
    this.lab,
    this.fileUrl,
    this.isPdf = false,
    this.recordId,
  });

  final int id;
  final DocCategory category;
  final String icon;
  final String title;
  final String source;
  final String date;
  final String summary;
  final DocKind kind;
  final List<LabRowModel> rows;
  final String? lab;

  /// رابط الملف الحقيقي اللي رفعه المريض (Cloudinary)، أو null.
  final String? fileUrl;
  final bool isPdf;

  /// id مستند المريض الأصلي (زي `rx-<id>` للروشتات) — بيتحفظ عشان نعرف
  /// نفتح الروشتة الحقيقية بدل ما نعرض بيانات ناقصة.
  final String? recordId;

  /// id الروشتة الحقيقية لو المستند ده روشتة جاية من الدكتور، وإلا null.
  String? get rxId {
    final rid = recordId;
    if (rid == null || !rid.startsWith('rx-')) return null;
    final id = rid.substring(3).trim();
    return id.isEmpty ? null : id;
  }

  /// رابط صورة للعرض: للصور الرابط نفسه، وللـ PDF أول صفحة كصورة.
  String? get imageUrl {
    final u = fileUrl;
    if (u == null || u.isEmpty) return null;
    if (!isPdf) return u;
    return u.toLowerCase().endsWith('.pdf')
        ? '${u.substring(0, u.length - 4)}.jpg'
        : u;
  }

bool get hasHighResult => rows.any((r) => r.high);
  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category.name,
        'icon': icon,
        'title': title,
        'source': source,
        'date': date,
        'summary': summary,
        'kind': kind.name,
        'rows': rows.map((r) => r.toMap()).toList(),
        'lab': lab,
        'recordId': recordId,
      };

  /// [m] must be a `Map<String, dynamic>`. Hive returns `Map<dynamic, dynamic>`,
  /// so convert first: `Map<String, dynamic>.from(raw as Map)`.
  factory MedicalDocumentModel.fromMap(Map<String, dynamic> m) =>
      MedicalDocumentModel(
        id: m['id'] as int,
        category: DocCategory.values.byName(m['category'] as String),
        icon: m['icon'] as String,
        title: m['title'] as String,
        source: m['source'] as String,
        date: m['date'] as String,
        summary: m['summary'] as String,
        kind: DocKind.values.byName(m['kind'] as String),
        rows: ((m['rows'] as List?) ?? const [])
            .map((e) => LabRowModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        lab: m['lab'] as String?,
        recordId: m['recordId']?.toString(),
      );

  /// مستند رفعه المريض من شاشة «السجلات الطبية» بتاعته (MedicalRecordModel
  /// بتاع المريض: title/category/fileType/date/sharedWith) معروض بصيغة
  /// شاشة الدكتور. [id] رقم تسلسلي بيتولد وقت العرض.
  factory MedicalDocumentModel.fromPatientRecord(
      Map<String, dynamic> m, int id) {
    final cat = m['category']?.toString() ?? '';
    final (category, kind, icon) = switch (cat) {
      'imaging' => (DocCategory.rad, DocKind.xray, '🩻'),
      'prescriptions' => (DocCategory.rx, DocKind.rx, '📄'),
      _ => (DocCategory.lab, DocKind.lab, '🧪'),
    };
    final date = DateTime.tryParse(m['date']?.toString() ?? '');
    final sharedWith = m['sharedWith']?.toString() ?? '';
    return MedicalDocumentModel(
      id: id,
      category: category,
      icon: icon,
      title: m['title']?.toString() ?? '',
      source: sharedWith.isEmpty ? 'المريض' : sharedWith,
      date: date == null ? '' : DateFormatter.dayMonth(date),
      summary: 'مستند مرفوع من المريض',
      kind: kind,
      fileUrl: m['fileUrl']?.toString(),
      isPdf: m['fileType']?.toString() == 'pdf',
      recordId: m['id']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        id, category, icon, title, source, date, summary, kind, rows, lab,
        fileUrl, isPdf, recordId,
      ];
}
