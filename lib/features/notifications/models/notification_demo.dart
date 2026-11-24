import 'notification_model.dart';

/// Demo notifications saved in Hive the first time a list is opened.
/// TODO: delete when real notifications arrive (Firebase / server).
class NotificationDemo {
  NotificationDemo._();

  /// [ownerKey] looks like "doctor:me", "assistant:me" or "patient:me".
  static List<NotificationModel> forOwner(String ownerKey, {DateTime? now}) {
    final t = now ?? DateTime.now();
    DateTime ago({int minutes = 0, int hours = 0}) =>
        t.subtract(Duration(minutes: minutes, hours: hours));

    if (ownerKey.startsWith('doctor:')) {
      return [
        NotificationModel(
          id: 'demo-d1',
          kind: NotificationKind.cancellation,
          title: 'إلغاء حجز',
          body: 'تم إلغاء حجز المريض (سارة أحمد) لموعد اليوم 04:30 م',
          highlights: const ['سارة أحمد', '04:30 م'],
          createdAt: ago(minutes: 3),
        ),
        NotificationModel(
          id: 'demo-d2',
          kind: NotificationKind.assistantActivity,
          title: 'نشاط المساعد',
          body: 'قام المساعد بتحديث حالة الطابور وإتمام كشف 10 حالات اليوم',
          highlights: const ['10 حالات'],
          createdAt: ago(minutes: 40),
        ),
        NotificationModel(
          id: 'demo-d3',
          kind: NotificationKind.dailyReport,
          title: 'تقرير كشوفات اليوم',
          body: 'اكتمل جدول كشوفات اليوم بإجمالي 15 حالة كشف ومتابعة',
          highlights: const ['15 حالة'],
          createdAt: ago(hours: 2),
          actionLabel: 'عرض التقرير',
        ),
      ];
    }

    if (ownerKey.startsWith('assistant:')) {
      return [
        NotificationModel(
          id: 'demo-a1',
          kind: NotificationKind.cancellation,
          title: 'إلغاء حجز',
          body: 'تم إلغاء حجز المريض (سارة أحمد) لموعد اليوم 04:30 م',
          highlights: const ['سارة أحمد', '04:30 م'],
          createdAt: ago(minutes: 3),
          urgent: true,
          actionLabel: '📣 إتاحة الموعد لقائمة الانتظار',
          doneBody: 'تم إرسال الموعد المتاح 04:30 م للمرضى في قائمة الانتظار.',
          doneBadge: 'تم الإخطار ✅',
          doneMessage: 'تم إتاحة الموعد لقائمة الانتظار',
        ),
        NotificationModel(
          id: 'demo-a2',
          kind: NotificationKind.payment,
          title: 'دفع أونلاين',
          body: 'تم إتمام دفع كشف أونلاين للمريض (أحمد محمود) عبر Paymob',
          highlights: const ['أحمد محمود', 'Paymob'],
          createdAt: ago(minutes: 15),
          badge: 'تم الدفع 350 ج.م ✅',
        ),
        NotificationModel(
          id: 'demo-a3',
          kind: NotificationKind.patientArrived,
          title: 'وصول مريض',
          body: 'قام المريض (خالد عمر) بتأكيد الوصول عبر التطبيق',
          highlights: const ['خالد عمر'],
          createdAt: ago(minutes: 20),
          badge: 'في صالة الانتظار',
        ),
        NotificationModel(
          id: 'demo-a4',
          kind: NotificationKind.scheduleChange,
          title: 'تعديل الجدول',
          body: 'قام د. أحمد بتعديل ساعات العمل ليوم الغد لتنتهي 08:00 م',
          highlights: const ['08:00 م'],
          createdAt: ago(hours: 1),
          isRead: true,
        ),
      ];
    }

    if (ownerKey.startsWith('patient:')) {
      return [
        NotificationModel(
          id: 'demo-p1',
          kind: NotificationKind.slotAvailable,
          title: 'أتيح موعد جديد الآن!',
          body: 'اضغط لتأكيد حجزك قبل فوات الأوان',
          createdAt: ago(minutes: 2),
          actionLabel: 'تأكيد الحجز الآن',
          doneTitle: 'تم تأكيد حجزك',
          doneBody: 'ستصلك رسالة بتفاصيل الموعد الجديد.',
          doneMessage: 'تم تأكيد حجزك',
        ),
        NotificationModel(
          id: 'demo-p2',
          kind: NotificationKind.queueNear,
          title: 'اقترب دورك!',
          body: 'باقي 2 مرضى أمامك في العيادة',
          createdAt: ago(minutes: 10),
        ),
        NotificationModel(
          id: 'demo-p3',
          kind: NotificationKind.appointmentConfirmed,
          title: 'تم تأكيد موعدك',
          body: 'تم تأكيد موعدك مع د. أحمد يوم الخميس الساعة 05:00 م',
          createdAt: ago(hours: 1),
        ),
      ];
    }
    return const [];
  }
}
