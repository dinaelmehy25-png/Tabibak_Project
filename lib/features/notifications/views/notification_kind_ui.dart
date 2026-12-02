import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/notification_model.dart';

/// One icon per kind, shared by the doctor, assistant and patient screens.
extension NotificationKindUi on NotificationKind {
  IconData get icon => switch (this) {
        NotificationKind.cancellation => Icons.event_busy_outlined,
        NotificationKind.appointmentConfirmed => Icons.calendar_today_rounded,
        NotificationKind.booking => Icons.event_available_outlined,
        NotificationKind.slotAvailable => Icons.notifications_active_rounded,
        NotificationKind.queueNear => Icons.access_time_rounded,
        NotificationKind.queue => Icons.groups_outlined,
        NotificationKind.payment => Icons.credit_card,
        NotificationKind.patientArrived => Icons.how_to_reg_outlined,
        NotificationKind.assistantActivity => Icons.check_circle_outline,
        NotificationKind.scheduleChange => Icons.edit_calendar_outlined,
        NotificationKind.dailyReport => Icons.description_outlined,
        NotificationKind.prescription => Icons.medication_outlined,
        NotificationKind.general => Icons.notifications_none_rounded,
      };
}

/// Shows [body] with the parts listed in [highlights] in bold.
List<TextSpan> notificationSpans(
  String body,
  List<String> highlights, {
  TextStyle? bold,
}) {
  final boldStyle = bold ??
      const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      );
  final spans = <TextSpan>[];
  var rest = body;
  while (rest.isNotEmpty) {
    var hitIndex = -1;
    var hit = '';
    for (final h in highlights) {
      if (h.isEmpty) continue;
      final i = rest.indexOf(h);
      if (i != -1 && (hitIndex == -1 || i < hitIndex)) {
        hitIndex = i;
        hit = h;
      }
    }
    if (hitIndex == -1) {
      spans.add(TextSpan(text: rest));
      break;
    }
    if (hitIndex > 0) spans.add(TextSpan(text: rest.substring(0, hitIndex)));
    spans.add(TextSpan(text: hit, style: boldStyle));
    rest = rest.substring(hitIndex + hit.length);
  }
  return spans;
}
