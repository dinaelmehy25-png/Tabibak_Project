import 'package:equatable/equatable.dart';

/// Choices shown in the pickers of the edit-profile screen.
abstract final class DoctorProfileOptions {
  static const specialties = <String>[
    'أمراض الباطنية والسكر',
    'جراحة العظام والمفاصل',
    'طب الأطفال',
    'طب وجراحة الأسنان',
    'طب وجراحة العيون',
    'المخ والأعصاب',
    'النساء والتوليد',
  ];
  static const degrees = <String>[
    'استشاري - دكتوراه جامعة القاهرة',
    'استشاري - زمالة الكلية الملكية',
    'أخصائي - ماجستير',
    'ممارس عام - بكالوريوس الطب',
  ];
  static const genders = <String>['ذكر', 'أنثى'];
}

/// Personal + professional data of the doctor (stored in the Hive box
/// `HiveService.doctors` under the key `profile:<id>`).
class DoctorProfileModel extends Equatable {
  const DoctorProfileModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.nationalId,
    required this.gender,
    required this.specialty,
    this.subSpecialties = const [],
    required this.degree,
    required this.licenseNumber,
    this.bio = '',
    required this.consultationFee,
    required this.followUpFee,
    required this.clinicAddress,
    this.certificateNote = 'تم رفع الشهادة منذ 3 أشهر',
    this.certificateFileName,
    this.certificateFileSize,
    this.syndicateVerified = true,
  });

  final String id;
  final String name;

  /// 10 digits without the country code (e.g. 1001234567).
  final String phone;
  final String email;
  final String nationalId;
  final String gender;
  final String specialty;
  final List<String> subSpecialties;
  final String degree;
  final String licenseNumber;
  final String bio;
  final int consultationFee;
  final int followUpFee;
  final String clinicAddress;
  final String certificateNote;

  /// Name / size (bytes) of the last picked certificate file.
  final String? certificateFileName;
  final int? certificateFileSize;
  final bool syndicateVerified;

  /// First two letters after the title ("د. أحمد حسام" -> "أح").
  String get initials {
    final clean = name.replaceFirst(RegExp(r'^د\.?\s*'), '').trim();
    return clean.length <= 2 ? clean : clean.substring(0, 2);
  }

  DoctorProfileModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? nationalId,
    String? gender,
    String? specialty,
    List<String>? subSpecialties,
    String? degree,
    String? bio,
    int? consultationFee,
    int? followUpFee,
    String? clinicAddress,
    String? certificateNote,
    String? certificateFileName,
    int? certificateFileSize,
  }) {
    return DoctorProfileModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      nationalId: nationalId ?? this.nationalId,
      gender: gender ?? this.gender,
      specialty: specialty ?? this.specialty,
      subSpecialties: subSpecialties ?? this.subSpecialties,
      degree: degree ?? this.degree,
      licenseNumber: licenseNumber,
      bio: bio ?? this.bio,
      consultationFee: consultationFee ?? this.consultationFee,
      followUpFee: followUpFee ?? this.followUpFee,
      clinicAddress: clinicAddress ?? this.clinicAddress,
      certificateNote: certificateNote ?? this.certificateNote,
      certificateFileName: certificateFileName ?? this.certificateFileName,
      certificateFileSize: certificateFileSize ?? this.certificateFileSize,
      syndicateVerified: syndicateVerified,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'nationalId': nationalId,
        'gender': gender,
        'specialty': specialty,
        'subSpecialties': subSpecialties,
        'degree': degree,
        'licenseNumber': licenseNumber,
        'bio': bio,
        'consultationFee': consultationFee,
        'followUpFee': followUpFee,
        'clinicAddress': clinicAddress,
        'certificateNote': certificateNote,
        'certificateFileName': certificateFileName,
        'certificateFileSize': certificateFileSize,
        'syndicateVerified': syndicateVerified,
      };

  /// [m] must be a `Map<String, dynamic>`. Hive returns `Map<dynamic, dynamic>`,
  /// so convert first: `Map<String, dynamic>.from(raw as Map)`.
  factory DoctorProfileModel.fromMap(Map<String, dynamic> m) =>
      DoctorProfileModel(
        id: m['id'] as String,
        name: m['name'] as String,
        phone: m['phone'] as String,
        email: m['email'] as String,
        nationalId: m['nationalId'] as String,
        gender: m['gender'] as String,
        specialty: m['specialty'] as String,
        subSpecialties:
            List<String>.from((m['subSpecialties'] as List?) ?? const []),
        degree: m['degree'] as String,
        licenseNumber: m['licenseNumber'] as String,
        bio: (m['bio'] as String?) ?? '',
        consultationFee: m['consultationFee'] as int,
        followUpFee: m['followUpFee'] as int,
        clinicAddress: m['clinicAddress'] as String,
        certificateNote: (m['certificateNote'] as String?) ?? '',
        certificateFileName: m['certificateFileName'] as String?,
        certificateFileSize: m['certificateFileSize'] as int?,
        syndicateVerified: (m['syndicateVerified'] as bool?) ?? false,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        email,
        nationalId,
        gender,
        specialty,
        subSpecialties,
        degree,
        licenseNumber,
        bio,
        consultationFee,
        followUpFee,
        clinicAddress,
        certificateNote,
        certificateFileName,
        certificateFileSize,
        syndicateVerified,
      ];
}
