import 'package:equatable/equatable.dart';

/// Color family of a card (used by the doctor design).
enum NotificationTone { alert, success, info }

/// Tabs. A tab shows every notification whose kind belongs to the group.
///   assistant tabs: الكل / إلغاء المواعيد (appointments) / مدفوعات (payments) / الوصول (arrivals)
///   patient tabs  : الكل / المواعيد (appointments) / قائمة الانتظار (queue)
enum NotificationGroup { appointments, queue, payments, arrivals, general }

/// What the notification is about. One list for ALL roles.
/// The server sends it as `data.type` (see [fromName] for accepted names).
enum NotificationKind {
  // appointments
  cancellation(NotificationTone.alert, NotificationGroup.appointments),
  appointmentConfirmed(NotificationTone.info, NotificationGroup.appointments),
  booking(NotificationTone.info, NotificationGroup.appointments),
  // queue / waitlist
  slotAvailable(NotificationTone.info, NotificationGroup.queue),
  queueNear(NotificationTone.info, NotificationGroup.queue),
  queue(NotificationTone.info, NotificationGroup.queue),
  // payments / arrivals
  payment(NotificationTone.success, NotificationGroup.payments),
  patientArrived(NotificationTone.info, NotificationGroup.arrivals),
  // general
  assistantActivity(NotificationTone.success, NotificationGroup.general),
  scheduleChange(NotificationTone.info, NotificationGroup.general),
  dailyReport(NotificationTone.info, NotificationGroup.general),
  // روشتة جديدة وصلت للمريض من الدكتور
  prescription(NotificationTone.success, NotificationGroup.general),
  general(NotificationTone.info, NotificationGroup.general);

  const NotificationKind(this.tone, this.group);

  final NotificationTone tone;
  final NotificationGroup group;

  /// Old names used by the first assistant version still work.
  static const Map<String, NotificationKind> _aliases = {
    'cancel': cancellation,
    'pay': payment,
    'arrival': patientArrived,
    'other': scheduleChange,
  };

  static NotificationKind fromName(String? name) {
    if (name == null) return general;
    final alias = _aliases[name];
    if (alias != null) return alias;
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    return general;
  }
}

/// One notification for the doctor, the assistant or the patient.
/// Stored in Hive: box `HiveService.notifications`, key `list:<ownerKey>`.
class NotificationModel extends Equatable {
  const NotificationModel({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.highlights = const [],
    this.isRead = false,
    this.urgent = false,
    this.badge,
    this.actionLabel,
    this.doneTitle,
    this.doneBody,
    this.doneBadge,
    this.doneMessage,
    this.isDone = false,
    this.doneAt,
    this.data = const {},
  });

  /// Unique id (the FCM `messageId` for pushed notifications).
  final String id;
  final NotificationKind kind;
  final String title;

  /// Plain text. Parts listed in [highlights] are shown in bold.
  final String body;
  final List<String> highlights;
  final DateTime createdAt;
  final bool isRead;

  /// Needs attention now (assistant: orange border + dot).
  final bool urgent;

  /// Small status chip under the text (e.g. "تم الدفع 350 ج.م ✅").
  final String? badge;

  /// Button text. If [doneBody]/[doneTitle] exist the button changes the card
  /// into its "done" version (assistant: release slot, patient: confirm booking).
  final String? actionLabel;
  final String? doneTitle;
  final String? doneBody;
  final String? doneBadge;

  /// Toast text after the action ("تم إتاحة الموعد لقائمة الانتظار").
  final String? doneMessage;
  final bool isDone;
  final DateTime? doneAt;

  /// بيانات إضافية للإجراءات (مثلاً appointmentId وqueueNumber في تأكيد الكاش).
  final Map<String, dynamic> data;

  // ── What the screens show ───────────────────────────────────────────────
  String get displayTitle => isDone ? (doneTitle ?? title) : title;
  String get displayBody => isDone ? (doneBody ?? body) : body;

  NotificationModel copyWith({
    bool? isRead,
    bool? urgent,
    bool? isDone,
    DateTime? doneAt,
    String? doneTitle,
    String? doneBody,
    String? doneMessage,
  }) =>
      NotificationModel(
        id: id,
        kind: kind,
        title: title,
        body: body,
        createdAt: createdAt,
        highlights: highlights,
        isRead: isRead ?? this.isRead,
        urgent: urgent ?? this.urgent,
        badge: badge,
        actionLabel: actionLabel,
        doneTitle: doneTitle ?? this.doneTitle,
        doneBody: doneBody ?? this.doneBody,
        doneBadge: doneBadge,
        doneMessage: doneMessage ?? this.doneMessage,
        isDone: isDone ?? this.isDone,
        doneAt: doneAt ?? this.doneAt,
        data: data,
      );

  /// "الآن" / "منذ 3 دقائق" / "منذ ساعتين" / "أمس 06:30 م" / "15/10/2026"
  String timeLabel({DateTime? now}) {
    final n = now ?? DateTime.now();
    final at = doneAt ?? createdAt;
    final diff = n.difference(at);
    if (diff.isNegative || diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) {
      return 'منذ ${_plural(diff.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق', 'دقيقة')}';
    }
    if (diff.inHours < 24) {
      return 'منذ ${_plural(diff.inHours, 'ساعة', 'ساعتين', 'ساعات', 'ساعة')}';
    }
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(at.year, at.month, at.day);
    if (today.difference(day).inDays == 1) return 'أمس ${_hm(at)}';
    return '${at.day.toString().padLeft(2, '0')}/'
        '${at.month.toString().padLeft(2, '0')}/${at.year}';
  }

  static String _plural(
      int n, String one, String two, String few, String many) {
    if (n == 1) return one;
    if (n == 2) return two;
    return n <= 10 ? '$n $few' : '$n $many';
  }

  static String _hm(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '${h.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}';
  }

  /// Build one from a pushed message (FCM). All `data` values are Strings.
  /// Server payload example:
  ///   notification: { title, body }
  ///   data: { type: "cancellation", highlights: "سارة أحمد|04:30 م",
  ///           urgent: "true", badge: "...", action: "عرض التقرير" }
  factory NotificationModel.fromPayload({
    required String id,
    String? title,
    String? body,
    Map<String, dynamic> data = const {},
    DateTime? receivedAt,
  }) {
    final raw = data['highlights'];
    final highlights = raw is String
        ? raw.split('|').where((s) => s.trim().isNotEmpty).toList()
        : <String>[];
    return NotificationModel(
      id: id,
      kind: NotificationKind.fromName(data['type'] as String?),
      title: title ?? (data['title'] as String?) ?? 'تنبيه',
      body: body ?? (data['body'] as String?) ?? '',
      highlights: highlights,
      createdAt: receivedAt ?? DateTime.now(),
      urgent: data['urgent'] == 'true',
      badge: data['badge'] as String?,
      actionLabel: data['action'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'kind': kind.name,
        'title': title,
        'body': body,
        'highlights': highlights,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'urgent': urgent,
        'badge': badge,
        'actionLabel': actionLabel,
        'doneTitle': doneTitle,
        'doneBody': doneBody,
        'doneBadge': doneBadge,
        'doneMessage': doneMessage,
        'isDone': isDone,
        'doneAt': doneAt?.toIso8601String(),
        'data': data,
      };

  /// [m] must be a `Map<String, dynamic>`. Hive returns `Map<dynamic, dynamic>`,
  /// so convert first: `Map<String, dynamic>.from(raw as Map)`.
  factory NotificationModel.fromMap(Map<String, dynamic> m) =>
      NotificationModel(
        id: m['id'] as String,
        kind: NotificationKind.fromName(m['kind'] as String?),
        title: m['title'] as String,
        body: m['body'] as String,
        highlights: List<String>.from((m['highlights'] as List?) ?? const []),
        createdAt: DateTime.parse(m['createdAt'] as String),
        isRead: (m['isRead'] as bool?) ?? false,
        urgent: (m['urgent'] as bool?) ?? false,
        badge: m['badge'] as String?,
        actionLabel: m['actionLabel'] as String?,
        doneTitle: m['doneTitle'] as String?,
        doneBody: m['doneBody'] as String?,
        doneBadge: m['doneBadge'] as String?,
        doneMessage: m['doneMessage'] as String?,
        isDone: (m['isDone'] as bool?) ?? false,
        doneAt:
            m['doneAt'] == null ? null : DateTime.parse(m['doneAt'] as String),
        data: (m['data'] as Map?)?.map((k, v) => MapEntry(k.toString(), v)) ??
            const {},
      );

  @override
  List<Object?> get props => [
        id,
        kind,
        title,
        body,
        highlights,
        createdAt,
        isRead,
        urgent,
        badge,
        actionLabel,
        doneTitle,
        doneBody,
        doneBadge,
        doneMessage,
        isDone,
        doneAt,
        data,
      ];
}
