import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/queue_ticket_model.dart';
import '../theme/text_styles.dart';
import 'status_badge.dart';
import '../../l10n/app_localizations.dart';

/// Row used in the patient tracker timeline and the assistant waiting list.
class QueueTicketTile extends StatelessWidget {
  const QueueTicketTile({
    super.key,
    required this.ticket,
    this.isMe = false,
    this.trailing,
  });

  final QueueTicketModel ticket;
  final bool isMe;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch (ticket.state) {
      TicketState.done => (AppLocalizations.of(context)!.done3, BadgeTone.muted),
      TicketState.inside => (AppLocalizations.of(context)!.insideNow, BadgeTone.primary),
      TicketState.next => (AppLocalizations.of(context)!.nextPatient2, BadgeTone.secondary),
      TicketState.absent => (AppLocalizations.of(context)!.absent, BadgeTone.danger),
      TicketState.waiting => (AppLocalizations.of(context)!.waiting2, BadgeTone.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isMe ? AppColors.secondary : AppColors.fieldBorder,
            width: isMe ? 1.5 : 1),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primarySoft,
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Text('${ticket.number}',
                style: AppTextStyles.badge
                    .copyWith(fontSize: 14, color: AppColors.primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(isMe ? AppLocalizations.of(context)!.you : ticket.patientName,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
          ),
          StatusBadge(label, tone: tone),
          if (trailing != null) ...[const SizedBox(width: 6), trailing!],
        ],
      ),
    );
  }
}
