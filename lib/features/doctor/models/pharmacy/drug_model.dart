import 'package:equatable/equatable.dart';

/// تصنيفات الفلتر في دليل الأدوية.
///
/// الداتا (egyptian-drugs.json) مفيهاش حقل تصنيف جاهز، فالتصنيف بيتحسب من
/// `drug_class` و`scientific_name` بكلمات مفتاحية (شوفي drug_repository.dart).
enum DrugCategory { all, antibiotic, chronic, pain }

/// دواء من قاعدة بيانات الأدوية المصرية.
class DrugModel extends Equatable {
  const DrugModel({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.scientificName,
    required this.manufacturer,
    required this.drugClass,
    required this.route,
    this.priceEgp,
    this.alternativesCount = 0,
  });

  /// معرّف ثابت (اسم + شركة) بيتحسب وقت قراءة الملف.
  final String id;
  final String nameEn;

  /// الاسم العربي نطق صوتي للاسم الإنجليزي (مش اسم رسمي) — للبحث والعرض فقط.
  final String nameAr;
  final String scientificName;
  final String manufacturer;
  final String drugClass;

  /// طريقة الاستخدام (oral, topical, injection...).
  final String route;

  /// السعر بالجنيه، أو null لو مش متوفر.
  final double? priceEgp;

  /// عدد البدائل بنفس المادة الفعالة (بيتحسب في الـ repository، مش بيتخزن).
  final int alternativesCount;

  bool get hasPrice => priceEgp != null && priceEgp! > 0;

  String get displayName {
    if (nameAr.isNotEmpty && nameEn.isNotEmpty) return '$nameAr - $nameEn';
    return nameAr.isNotEmpty ? nameAr : nameEn;
  }

  /// فرق السعر بين [original] وهذا الدواء (موجب = أرخص)، أو null لو مجهول.
  double? savingVs(DrugModel original) {
    if (!hasPrice || !original.hasPrice) return null;
    return original.priceEgp! - priceEgp!;
  }

  DrugModel copyWith({String? id, int? alternativesCount}) => DrugModel(
        id: id ?? this.id,
        nameEn: nameEn,
        nameAr: nameAr,
        scientificName: scientificName,
        manufacturer: manufacturer,
        drugClass: drugClass,
        route: route,
        priceEgp: priceEgp,
        alternativesCount: alternativesCount ?? this.alternativesCount,
      );

  static String _s(dynamic v) => v?.toString().trim() ?? '';

  static double? _price(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.trim());
    return null;
  }

  /// من سجل في egyptian-drugs.json (المفاتيح زي الـ README).
  factory DrugModel.fromJson(Map<String, dynamic> j, {String id = ''}) =>
      DrugModel(
        id: id,
        nameEn: _s(j['commercial_name_en']),
        nameAr: _s(j['commercial_name_ar']),
        scientificName: _s(j['scientific_name']),
        manufacturer: _s(j['manufacturer']),
        drugClass: _s(j['drug_class']),
        route: _s(j['route']),
        priceEgp: _price(j['price_egp']),
      );

  /// للتخزين في Hive.
  factory DrugModel.fromMap(Map<dynamic, dynamic> m) => DrugModel(
        id: _s(m['id']),
        nameEn: _s(m['name_en']),
        nameAr: _s(m['name_ar']),
        scientificName: _s(m['scientific_name']),
        manufacturer: _s(m['manufacturer']),
        drugClass: _s(m['drug_class']),
        route: _s(m['route']),
        priceEgp: _price(m['price_egp']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name_en': nameEn,
        'name_ar': nameAr,
        'scientific_name': scientificName,
        'manufacturer': manufacturer,
        'drug_class': drugClass,
        'route': route,
        'price_egp': priceEgp,
      };

  @override
  List<Object?> get props => [
        id,
        nameEn,
        nameAr,
        scientificName,
        manufacturer,
        drugClass,
        route,
        priceEgp,
        alternativesCount,
      ];
}
