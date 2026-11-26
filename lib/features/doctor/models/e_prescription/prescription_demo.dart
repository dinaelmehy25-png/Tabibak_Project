import 'prescription_model.dart';

/// Demo prescription used the FIRST time a patient's prescription opens.
/// TODO: delete when real consultations create the prescription.
class PrescriptionDemo {
  PrescriptionDemo._();

  static PrescriptionModel draft({
    required String patientId,
    required String patientName,
    required int patientAge,
    required String doctorId,
    required String doctorName,
    required String doctorTitle,
    String? diagnosis,
  }) {
    final base = PrescriptionModel.empty(
      patientId: patientId,
      patientName: patientName,
      patientAge: patientAge,
      doctorId: doctorId,
      doctorName: doctorName,
      doctorTitle: doctorTitle,
      diagnosis: diagnosis ?? 'التهاب حاد بالحلق وشعب هوائية',
    );
    return base.copyWith(
      medicines: const [
        MedicineItemModel(
          id: 1,
          name: 'أوجمنتين 1 جرام - Augmentin 1g Tablets',
          frequency: 'كل 12 ساعة (مرتين يومياً)',
          days: 7,
          meal: 'بعد الأكل 🍽️',
          notes: 'قبل النوم مع شرب ماء وفير',
        ),
        MedicineItemModel(
          id: 2,
          name: 'ميوكوسولفان 30 مجم - Mucosolvan 30mg Tablets',
          frequency: 'كل 8 ساعات (3 مرات يومياً)',
          days: 5,
          meal: 'بعد الأكل 🍽️',
          notes: 'مع كوب ماء دافئ',
        ),
      ],
      nextMedicineId: 3,
      tests: [
        for (final t in PrescriptionOptions.defaultTests)
          TestOrderModel(t,
              selected: t.contains('CBC') || t.contains('أشعة عادية')),
      ],
      advice: 'الراحة التامة لمدة 3 أيام مع تجنب المشروبات الباردة',
    );
  }
}
