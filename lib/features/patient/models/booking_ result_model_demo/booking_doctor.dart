import 'package:tabibak/features/patient/models/doctor_directory_model.dart';
import 'package:tabibak/features/patient/models/doctor_model.dart'
    as patient_profile;

/// الدكتور المختار للحجز: بيتمرر من دليل الأطباء/الرئيسية/البروفايل
/// لشاشة الحجز، ومنها للموعد والدفع. كده الحجز بيبقى بالدكتور الحقيقي
/// اللي المريض اختاره، مش بيانات ثابتة.
class BookingDoctor {
  final String id;
  final String name;
  final String specialty;
  final String location;
  final double rating;
  final int price;

  const BookingDoctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.location,
    required this.rating,
    required this.price,
  });

  /// من كارت الدكتور في الدليل/الرئيسية.
  factory BookingDoctor.fromDirectory(DoctorModel d) => BookingDoctor(
        id: d.id,
        name: d.name,
        specialty: d.title.isNotEmpty ? d.title : d.specialty,
        location: d.location,
        rating: d.rating,
        price: d.price,
      );

  /// من بروفايل الدكتور (نسخة المريض).
  factory BookingDoctor.fromProfile(patient_profile.DoctorProfileModel p) =>
      BookingDoctor(
        id: p.id,
        name: p.name,
        specialty: p.specialty,
        location: p.address,
        rating: p.rating,
        price: p.price,
      );

  /// احتياطي لو الشاشة اتفتحت من غير دكتور (نفس بيانات الديمو القديمة).
  static const BookingDoctor fallback = BookingDoctor(
    id: '',
    name: 'د. أحمد حسام',
    specialty: 'استشاري أمراض القلب والأوعية الدموية',
    location: 'مدينة نصر، القاهرة',
    rating: 4.8,
    price: 350,
  );

  /// «د. أحمد حسام» → «أح»
  String get initials => name
      .replaceFirst('د. ', '')
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0])
      .join();

  String get ratingLabel => rating.toStringAsFixed(1);
}
