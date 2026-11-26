/// بيانات الملف الشخصي للمريض.
/// بتتخزن في Hive على شكل Map عشان مانحتاجش TypeAdapter ولا build_runner.
class PatientProfileModel {
  final String fullName;
  final String phone;
  final String email;
  final DateTime birthDate;
  final String city;
  final String bloodType;
  final int height; // سم
  final int weight; // كجم
  final List<String> chronicDiseases;
  final bool notificationsEnabled;
  final String language;

  /// مكان صورة البروفايل على الموبايل، أو null لو مفيش صورة.
  final String? photoPath;

  const PatientProfileModel({
    required this.fullName,
    required this.phone,
    required this.email,
    required this.birthDate,
    required this.city,
    required this.bloodType,
    required this.height,
    required this.weight,
    required this.chronicDiseases,
    required this.notificationsEnabled,
    required this.language,
    this.photoPath,
  });

  /// بيانات مؤقتة لحد ما الـ API يجهز.
  factory PatientProfileModel.fake() {
    return PatientProfileModel(
      fullName: 'أحمد محمد علي',
      phone: '0100 123 4567',
      email: 'ahmed.mohamed@email.com',
      birthDate: DateTime(1990, 3, 15),
      city: 'القاهرة، مدينة نصر',
      bloodType: 'O+',
      height: 178,
      weight: 82,
      chronicDiseases: const ['ضغط الدم'],
      notificationsEnabled: true,
      language: 'العربية',
    );
  }

  /// السن محسوب من تاريخ الميلاد.
  int get age {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      years--;
    }
    return years;
  }

  /// أول حرف من الاسم (للصورة الرمزية).
  String get initial => fullName.isEmpty ? '' : fullName.substring(0, 1);

  PatientProfileModel copyWith({
    String? fullName,
    String? phone,
    DateTime? birthDate,
    String? city,
    String? bloodType,
    int? height,
    int? weight,
    List<String>? chronicDiseases,
    bool? notificationsEnabled,
    String? language,
    String? photoPath,
    bool clearPhoto = false, // true = remove the photo (photoPath → null)
  }) {
    return PatientProfileModel(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email,
      birthDate: birthDate ?? this.birthDate,
      city: city ?? this.city,
      bloodType: bloodType ?? this.bloodType,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'birthDate': birthDate.toIso8601String(),
      'city': city,
      'bloodType': bloodType,
      'height': height,
      'weight': weight,
      'chronicDiseases': chronicDiseases,
      'notificationsEnabled': notificationsEnabled,
      'language': language,
      'photoPath': photoPath,
    };
  }

  factory PatientProfileModel.fromMap(Map<String, dynamic> map) {
    return PatientProfileModel(
      fullName: map['fullName'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      birthDate: DateTime.tryParse(map['birthDate'] ?? '') ?? DateTime(2000),
      city: map['city'] ?? '',
      bloodType: map['bloodType'] ?? '',
      height: map['height'] ?? 0,
      weight: map['weight'] ?? 0,
      chronicDiseases: List<String>.from(map['chronicDiseases'] ?? []),
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      language: map['language'] ?? 'العربية',
      photoPath: map['photoPath'],
    );
  }
}
