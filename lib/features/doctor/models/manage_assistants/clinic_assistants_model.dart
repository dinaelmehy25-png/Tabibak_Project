import 'dart:math';
import 'package:equatable/equatable.dart';

/// كل بيانات الشاشة (الرمز + المساعدين) — الوحدة اللي بتتخزن في Hive.
class ClinicAssistantsModel extends Equatable {
  const ClinicAssistantsModel({
    required this.invite,
    required this.assistants,
  });

  final InviteCodeModel invite;
  final List<AssistantModel> assistants;

  ClinicAssistantsModel copyWith({
    InviteCodeModel? invite,
    List<AssistantModel>? assistants,
  }) =>
      ClinicAssistantsModel(
        invite: invite ?? this.invite,
        assistants: assistants ?? this.assistants,
      );

  factory ClinicAssistantsModel.fromMap(Map<dynamic, dynamic> m) =>
      ClinicAssistantsModel(
        invite: InviteCodeModel.fromMap(m['invite'] as Map),
        assistants: ((m['assistants'] as List?) ?? const [])
            .map((e) => AssistantModel.fromMap(e as Map))
            .toList(),
      );

  Map<String, dynamic> toMap() => {
        'invite': invite.toMap(),
        'assistants': assistants.map((e) => e.toMap()).toList(),
      };

  /// بيانات تجريبية مطابقة للشاشة (لحد ما الـ API يتوصل).
  factory ClinicAssistantsModel.demo({DateTime? now}) {
    final t = now ?? DateTime.now();
    return ClinicAssistantsModel(
      invite: InviteCodeModel(
        code: 'SHIFAA-8921-MNF',
        expiresAt: t.add(InviteCodeModel.ttl - const Duration(seconds: 18)),
      ),
      assistants: const [
        AssistantModel(
          id: '1',
          name: 'سارة محمود أحمد',
          since: '15 أغسطس 2026',
          presence: 'نشط الآن',
          permissions: ['إدارة الطابور', 'الحجز اليدوي', 'تأكيد الطلبات'],
        ),
        AssistantModel(
          id: '2',
          name: 'نورهان عادل فتحي',
          since: '2 سبتمبر 2026',
          presence: 'آخر ظهور منذ ساعتين',
          permissions: ['إدارة الطابور', 'الحجز اليدوي'],
        ),
      ],
    );
  }

  @override
  List<Object?> get props => [invite, assistants];
}

/// مساعد مرتبط بالعيادة.
class AssistantModel extends Equatable {
  const AssistantModel({
    required this.id,
    required this.name,
    required this.since,
    required this.presence,
    required this.permissions,
    this.enabled = true,
  });

  final String id;
  final String name;

  /// تاريخ الربط كنص جاهز للعرض (مثال: "15 أغسطس 2026").
  final String since;

  /// حالة التواجد (مثال: "نشط الآن").
  final String presence;
  final List<String> permissions;
  final bool enabled;

  /// أول حرف من أول اسمين (سارة محمود -> "سم").
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return parts.first.substring(0, 1) +
        (parts.length > 1 ? parts[1].substring(0, 1) : '');
  }

  AssistantModel copyWith({bool? enabled}) => AssistantModel(
        id: id,
        name: name,
        since: since,
        presence: presence,
        permissions: permissions,
        enabled: enabled ?? this.enabled,
      );

  factory AssistantModel.fromMap(Map<dynamic, dynamic> m) => AssistantModel(
        id: m['id'].toString(),
        name: m['name'] as String? ?? '',
        since: m['since'] as String? ?? '',
        presence: m['presence'] as String? ?? '',
        permissions: ((m['permissions'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        enabled: m['enabled'] as bool? ?? true,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'since': since,
        'presence': presence,
        'permissions': permissions,
        'enabled': enabled,
      };

  @override
  List<Object?> get props =>
      [id, name, since, presence, permissions, enabled];
}

/// رمز دعوة المساعد (Clinic Code) بتاريخ انتهاء، فالمتبقي بيتحسب من الوقت
/// الفعلي وبيفضل صح حتى لو التطبيق اتقفل واتفتح.
class InviteCodeModel extends Equatable {
  const InviteCodeModel({required this.code, required this.expiresAt});

  /// مدة صلاحية الرمز: 24 ساعة.
  static const Duration ttl = Duration(hours: 24);

  final String code;
  final DateTime expiresAt;

  /// الثواني المتبقية (لا تقل عن صفر).
  int secondsLeft(DateTime now) {
    final s = expiresAt.difference(now).inSeconds;
    return s < 0 ? 0 : s;
  }

  /// رمز جديد بصيغة SHIFAA-1234-MNF.
  factory InviteCodeModel.generate(
    DateTime now, {
    Random? random,
    String clinicSuffix = 'MNF',
  }) {
    final n = 1000 + (random ?? Random()).nextInt(9000);
    return InviteCodeModel(
      code: 'SHIFAA-$n-$clinicSuffix',
      expiresAt: now.add(ttl),
    );
  }

  factory InviteCodeModel.fromMap(Map<dynamic, dynamic> m) => InviteCodeModel(
        code: m['code'] as String? ?? '',
        expiresAt: DateTime.parse(m['expires_at'] as String),
      );

  Map<String, dynamic> toMap() =>
      {'code': code, 'expires_at': expiresAt.toIso8601String()};

  @override
  List<Object?> get props => [code, expiresAt];
}
