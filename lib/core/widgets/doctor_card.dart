import 'package:flutter/material.dart';

import '../theme/text_styles.dart';
import 'avatar.dart';
import 'custom_button.dart';
import 'section_card.dart';
import 'status_badge.dart';
import '../../l10n/app_localizations.dart';

/// Doctor row used in the directory, home "top doctors" and search results.
class DoctorCard extends StatelessWidget {
  const DoctorCard({
    super.key,
    required this.name,
    required this.title,
    required this.rating,
    required this.reviewsCount,
    required this.price,
    this.location,
    this.waitMinutes,
    this.onDetails,
    this.onBook,
    this.initials,
  });

  final String name;
  final String title;
  final double rating;
  final int reviewsCount;
  final num price;
  final String? location;
  final int? waitMinutes;
  final String? initials;
  final VoidCallback? onDetails;
  final VoidCallback? onBook;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            AppAvatar(size: 60, initials: initials, verified: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: AppTextStyles.body
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(title, style: AppTextStyles.caption),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 6, children: [
            StatusBadge(AppLocalizations.of(context)!.reviews(rating, reviewsCount)),
            if (waitMinutes != null)
              StatusBadge(AppLocalizations.of(context)!.waitMinutes(waitMinutes!), tone: BadgeTone.secondary),
            StatusBadge(AppLocalizations.of(context)!.feeEgp(price), tone: BadgeTone.secondary),
          ]),
          if (location != null) ...[
            const SizedBox(height: 8),
            Text('📍 $location', style: AppTextStyles.caption),
          ],
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: CustomButton(
                label: AppLocalizations.of(context)!.details,
                variant: ButtonVariant.outline,
                height: 44,
                onPressed: onDetails,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CustomButton(label: AppLocalizations.of(context)!.bookNow, height: 44, onPressed: onBook),
            ),
          ]),
        ],
      ),
    );
  }
}
