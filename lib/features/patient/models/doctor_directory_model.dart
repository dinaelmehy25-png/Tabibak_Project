import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A doctor as shown in the doctors directory list.
/// (The full profile model lives in doctor_model.dart.)
/// TODO(backend): add fromJson when the doctors endpoint contract is known.
class DoctorModel extends Equatable {
  const DoctorModel({
    required this.id,
    required this.name,
    required this.title,
    required this.specialty,
    required this.governorate,
    required this.area,
    required this.rating,
    required this.reviewsCount,
    required this.price,
    this.waitMinutes,
    this.distanceKm,
    this.avatarShade = 0,
    this.photoBytes,
  });

  final String id;
  final String name;

  /// e.g. "استشاري جراحة العظام والمفاصل - جامعة القاهرة"
  final String title;
  final String specialty;
  final String governorate;
  final String area;
  final double rating;
  final int reviewsCount;
  final int price;
  final int? waitMinutes;
  final double? distanceKm;

  /// 0..3 – which teal shade the avatar tile uses (the design varies it).
  final int avatarShade;

  /// صورة بروفايل الدكتور المنشورة من Firestore (null = نعرض الأحرف الأولى).
  final Uint8List? photoBytes;

  /// "المنوفية - شبين الكوم"
  String get location => '$governorate - $area';

  /// "د. محمد عبد الرحمن" -> "معا"
  String get initials => name
      .replaceFirst('د. ', '')
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => String.fromCharCode(w.runes.first))
      .join();

  @override
  List<Object?> get props =>
      [id, name, specialty, governorate, area, rating, price];
}
