import 'doctor_profile_model.dart';

/// Demo profile saved in Hive the first time the screen opens.
/// TODO: delete when the profile comes from the real sign-up / Firebase.
class DoctorProfileDemo {
  DoctorProfileDemo._();

  static DoctorProfileModel profile(String id) => DoctorProfileModel(
        id: id,
        name: 'د. أحمد حسام الدين',
        phone: '1001234567',
        email: 'dr.ahmed.hossam@tabibak.eg',
        nationalId: '29001011234567',
        gender: 'ذكر',
        specialty: DoctorProfileOptions.specialties.first,
        subSpecialties: const ['💊 السكر التراكمي', '🫀 أمراض الجهاز الهضمي'],
        degree: DoctorProfileOptions.degrees.first,
        licenseNumber: '#129845-EG',
        consultationFee: 350,
        followUpFee: 150,
        clinicAddress:
            'المنوفية - شبين الكوم - شارع الجلاء - برج الأطباء - الدور الثالث',
      );
}
