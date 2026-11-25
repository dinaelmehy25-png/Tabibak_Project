import 'medical_document_model.dart';
import 'patient_brief_model.dart';

/// Demo data used to fill Hive the first time the screen opens.
/// TODO: delete this file when real patient records are uploaded/synced.
class MedicalRecordsDemo {
  MedicalRecordsDemo._();

  static PatientBriefModel patient(String id) => PatientBriefModel(
        id: id,
        name: 'أحمد محمود أحمد',
        age: 38,
        gender: 'ذكر',
        conditions: const ['مريض سكر نوع ثانٍ'],
        allergies: const ['البنسلين'],
      );

  static const Map<int, String> notes = {
    1: 'تحسن ملحوظ في نسبة السكر التراكمي مقارنة بالشهر الماضي',
  };

  static const List<MedicalDocumentModel> documents = [
    MedicalDocumentModel(
      id: 1,
      category: DocCategory.lab,
      icon: '🧪',
      title: 'صورة دم كاملة CBC & سكر تراكمي HbA1c',
      source: 'معمل المختبر',
      date: '05 أكتوبر 2026',
      summary: 'النتيجة: HbA1c = 7.2% (مرتفع طفيفاً)',
      kind: DocKind.lab,
      lab: 'معمل المختبر',
      rows: [
        LabRowModel(test: 'HbA1c', result: '7.2', unit: '%', ref: '4.0 - 5.6', high: true),
        LabRowModel(test: 'Hemoglobin', result: '13.9', unit: 'g/dL', ref: '13.0 - 17.0'),
        LabRowModel(test: 'WBC', result: '7.1', unit: '10³/µL', ref: '4.0 - 11.0'),
        LabRowModel(test: 'RBC', result: '4.9', unit: '10⁶/µL', ref: '4.5 - 5.9'),
        LabRowModel(test: 'Platelets', result: '245', unit: '10³/µL', ref: '150 - 450'),
        LabRowModel(test: 'Hematocrit', result: '42', unit: '%', ref: '40 - 52'),
      ],
    ),
    MedicalDocumentModel(
      id: 2,
      category: DocCategory.rad,
      icon: '🩻',
      title: 'أشعة عادية على الصدر (Chest X-Ray)',
      source: 'مركز مصر للأشعة',
      date: '12 سبتمبر 2026',
      summary: 'الانطباع: مجال رئوي سليم',
      kind: DocKind.xray,
    ),
    MedicalDocumentModel(
      id: 3,
      category: DocCategory.rx,
      icon: '📄',
      title: 'روشتة زيارة سابقة - متابعة السكر',
      source: 'عيادة الباطنية',
      date: '28 أغسطس 2026',
      summary: 'دواء واحد مصروف',
      kind: DocKind.rx,
    ),
    MedicalDocumentModel(
      id: 4,
      category: DocCategory.lab,
      icon: '🧪',
      title: 'وظائف كلى وصورة دهون',
      source: 'معمل الهدى',
      date: '14 أغسطس 2026',
      summary: 'النتيجة: الكوليسترول الكلي = 212 مجم/دل (مرتفع طفيفاً)',
      kind: DocKind.lab,
      lab: 'معمل الهدى',
      rows: [
        LabRowModel(test: 'Creatinine', result: '0.9', unit: 'mg/dL', ref: '0.7 - 1.3'),
        LabRowModel(test: 'Urea', result: '28', unit: 'mg/dL', ref: '15 - 45'),
        LabRowModel(test: 'Total Cholesterol', result: '212', unit: 'mg/dL', ref: '< 200', high: true),
        LabRowModel(test: 'Triglycerides', result: '168', unit: 'mg/dL', ref: '< 150', high: true),
        LabRowModel(test: 'HDL', result: '44', unit: 'mg/dL', ref: '> 40'),
        LabRowModel(test: 'ALT', result: '24', unit: 'U/L', ref: '< 41'),
      ],
    ),
  ];
}
