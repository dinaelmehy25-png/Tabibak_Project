 import 'dart:io';

import 'package:equatable/equatable.dart';

import '../../../core/storage/hive_service.dart';

/// بيانات المساعد الشخصية. كلها في Hive (box الـ session)، وبعدين الـ API.
/// الاسم بيتخزن عن طريق HiveService.saveProfile، فالهوم بيتحدث لوحده.
/// باقي المفاتيح بنكتبها مباشرة في نفس الـ box من غير ما نعدّل hive_service.dart.
class AssistantProfileModel extends Equatable {
  const AssistantProfileModel({
    required this.name,
    required this.phone,
    required this.email,
    required this.birthDate,
    required this.governorate,
    required this.city,
    this.avatarPath,
    this.notificationsOn = true,
    this.language = 'ar',
  });

  final String name;
  final String phone; // 10 أرقام من غير +20
  final String email; // للعرض بس، مش بيتعدل
  final String birthDate; // yyyy-MM-dd أو فاضي
  final String governorate;
  final String city;
  final String? avatarPath;
  final bool notificationsOn;
  final String language; // 'ar' أو 'en'

  static const _profileKey = 'assistant_profile'; // phone, birthDate, governorate, city
  static const _avatarKey = 'assistant_avatar';
  static const _notificationsKey = 'assistant_notifications_on';
  static const _languageKey = 'app_language';

  static dynamic get _box => HiveService.box(HiveService.session);

  /// بيقرا من Hive. [fallbackPhone] و[fallbackEmail] من حساب Firebase لو مفيش بيانات محفوظة.
  static AssistantProfileModel load({String? fallbackName, String? fallbackPhone, String? fallbackEmail}) {
    final raw = _box.get(_profileKey);
    final p = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    return AssistantProfileModel(
      name: HiveService.userName ?? fallbackName ?? '',
      phone: _localPhone((p['phone'] as String?) ?? fallbackPhone ?? ''),
      email: fallbackEmail ?? (p['email'] as String?) ?? '',
      birthDate: (p['birthDate'] as String?) ?? '',
      governorate: (p['governorate'] as String?) ?? '',
      city: (p['city'] as String?) ?? '',
      avatarPath: validAvatar(_box.get(_avatarKey) as String?),
      notificationsOn: _box.get(_notificationsKey, defaultValue: true) as bool,
      language: _box.get(_languageKey, defaultValue: 'ar') as String,
    );
  }

  /// بيحفظ البيانات الشخصية (الاسم والموبايل والميلاد والمحافظة والمدينة).
  Future<void> save() async {
    await HiveService.saveProfile(name: name.trim());
    await _box.put(_profileKey, {
      'phone': phone.trim(),
      'email': email,
      'birthDate': birthDate,
      'governorate': governorate.trim(),
      'city': city.trim(),
    });
  }

  static Future<void> saveAvatar(String? path) =>
      path == null ? _box.delete(_avatarKey) : _box.put(_avatarKey, path);

  Future<void> saveNotifications(bool on) => _box.put(_notificationsKey, on);

  Future<void> saveLanguage(String code) => _box.put(_languageKey, code);

  /// بعد تسجيل الخروج: بنمسح بيانات الملف عشان ما تظهرش لحساب تاني. اللغة بتفضل.
  static Future<void> clear() async {
    await _box.delete(_profileKey);
    await _box.delete(_avatarKey);
    await _box.delete(_notificationsKey);
  }

  AssistantProfileModel copyWith({
    String? name,
    String? phone,
    String? birthDate,
    String? governorate,
    String? city,
    String? avatarPath,
    bool clearAvatar = false,
    bool? notificationsOn,
    String? language,
  }) =>
      AssistantProfileModel(
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email,
        birthDate: birthDate ?? this.birthDate,
        governorate: governorate ?? this.governorate,
        city: city ?? this.city,
        avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
        notificationsOn: notificationsOn ?? this.notificationsOn,
        language: language ?? this.language,
      );

  /// +2010... أو 010... → 10 أرقام تبدأ بـ 1
  static String _localPhone(String v) {
    var d = v.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('20')) d = d.substring(2);
    if (d.startsWith('0')) d = d.substring(1);
    return d;
  }

  /// الصورة لو الملف لسه موجود، وإلا null.
  static String? validAvatar(String? path) =>
      (path != null && File(path).existsSync()) ? path : null;

  @override
  List<Object?> get props =>
      [name, phone, email, birthDate, governorate, city, avatarPath, notificationsOn, language];
}
