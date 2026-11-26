import 'package:intl/intl.dart';

import '../../../core/storage/hive_service.dart';
import '../../notifications/cubit/notifications_cubit.dart';
import '../../notifications/models/notification_demo.dart';
import 'assistant_home_model.dart';
import 'queue_control_model.dart';

/// كل البيانات التجريبية لصفحة الهوم (الطابور، التنبيهات، قائمة الانتظار الذكية).
/// امسح الملف ده كله لما نربط بالـ API أو Firebase، وشيل سطر AssistantHomeDemo.seedIfEmpty
/// من assistant_home_cubit.dart.
class AssistantHomeDemo {
  AssistantHomeDemo._();

  static const _waitlistKey = 'smart_waitlist';

  static const _people = [
    ('أحمد محمود', 'د. سارة علي', 'كشف'),
    ('منى حسن', 'د. سارة علي', 'استشارة'),
    ('يوسف إبراهيم', 'د. كريم فؤاد', 'كشف'),
    ('هدى السيد', 'د. سارة علي', 'متابعة'),
    ('محمد عادل', 'د. كريم فؤاد', 'استشارة'),
    ('نورا خالد', 'د. سارة علي', 'كشف'),
  ];

  /// بيملا أي حاجة فاضية بداتا تجريبية.
  static Future<void> seedIfEmpty(String owner) async {
    await _seedQueue();
    await _seedNotifications(owner);
    await _seedWaitlist();
  }

  static Future<void> _seedQueue() async {
    if (QueueControlModel.load() == null) await QueueControlModel.sample().save();
  }

  static Future<void> _seedNotifications(String owner) async {
    if (NotificationsCubit.read(owner).isNotEmpty) return;
    for (final n in NotificationDemo.forOwner(owner)) {
      await NotificationsCubit.addTo(owner, n);
    }
  }

  static Future<void> _seedWaitlist() async {
    final box = HiveService.box(HiveService.appointments);
    final raw = box.get(_waitlistKey);
    if (raw is List && raw.isNotEmpty) return;
    final now = DateTime.now();
    await box.put(_waitlistKey, [
      for (final (i, p) in _people.indexed)
        WaitlistEntryModel(
          patientName: p.$1,
          doctorName: p.$2,
          date: DateFormat('yyyy-MM-dd', 'en').format(now.add(Duration(days: i % 3 + 1))),
          consultationType: p.$3,
          joinedAt: now.subtract(Duration(minutes: 12 * (i + 1))),
        ).toMap(),
    ]);
  }
}
