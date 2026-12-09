import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../cubits/admin_cubit.dart';
import '../cubits/admin_state.dart';
import '../models/doctor_request.dart';
import 'status_badge.dart';
import '../../../l10n/app_localizations.dart';

Future<void> showDoctorDetails(BuildContext context, String uid) {
  final cubit = context.read<AdminCubit>();
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _DoctorDetailsDialog(uid: uid),
    ),
  );
}

class _DoctorDetailsDialog extends StatefulWidget {
  const _DoctorDetailsDialog({required this.uid});
  final String uid;

  @override
  State<_DoctorDetailsDialog> createState() => _DoctorDetailsDialogState();
}

class _DoctorDetailsDialogState extends State<_DoctorDetailsDialog> {
  final _reason = TextEditingController();
  bool _rejecting = false;
  bool _suspending = false;
  bool _showReasonError = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _approve() async {
    final ok = await context.read<AdminCubit>().approve(widget.uid);
    if (ok && mounted) Navigator.of(context).pop();
  }

  Future<void> _reactivate() async {
    final ok = await context.read<AdminCubit>().reactivate(widget.uid);
    if (ok && mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmSuspend() async {
    if (_reason.text.trim().isEmpty) {
      setState(() => _showReasonError = true);
      return;
    }
    final ok = await context.read<AdminCubit>().suspend(widget.uid, _reason.text);
    if (ok && mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmReject() async {
    if (_reason.text.trim().isEmpty) {
      setState(() => _showReasonError = true);
      return;
    }
    final ok = await context.read<AdminCubit>().reject(widget.uid, _reason.text);
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final d = state.find(widget.uid);
        if (d == null) return const SizedBox.shrink();
        final busy = state.busyUid == d.uid;
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(d.name, style: AppTextStyles.h2)),
                      IconButton(
                        tooltip: AppLocalizations.of(context)!.close,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close,
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  StatusBadge(status: d.status),
                  const SizedBox(height: 16),
                  _row(AppLocalizations.of(context)!.email, d.email),
                  _row(AppLocalizations.of(context)!.specialty, d.specialty),
                  _row(AppLocalizations.of(context)!.degree, d.degree),
                  _row(AppLocalizations.of(context)!.registrationNumber, d.licenseNumber),
                  _row(AppLocalizations.of(context)!.experienceYears,
                      d.yearsOfExperience == null ? null : '${d.yearsOfExperience}'),
                  const SizedBox(height: 12),
                  Text(AppLocalizations.of(context)!.syndicateCard2, style: AppTextStyles.h3),
                  const SizedBox(height: 8),
                  _CardImage(url: d.syndicateCardUrl),
                  if ((d.status == DoctorRequestStatus.rejected ||
                      d.status == DoctorRequestStatus.suspended) &&
                      (d.rejectionReason ?? '').isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                        d.status == DoctorRequestStatus.suspended
                            ? AppLocalizations.of(context)!.suspensionReason
                            : AppLocalizations.of(context)!.rejectionReason,
                        style: AppTextStyles.h3),
                    const SizedBox(height: 6),
                    Text(d.rejectionReason!, style: AppTextStyles.body),
                  ],
                  const SizedBox(height: 20),
                  if (_rejecting || _suspending) ...[
                    CustomTextField(
                      label: _suspending ? AppLocalizations.of(context)!.suspensionReasonRequired : AppLocalizations.of(context)!.rejectionReasonRequired,
                      hint: _suspending
                          ? AppLocalizations.of(context)!.writeTheReasonForSuspending
                          : AppLocalizations.of(context)!.writeWhatTheDoctorNeeds,
                      controller: _reason,
                      maxLines: 3,
                      enabled: !busy,
                      onChanged: (_) {
                        if (_showReasonError) {
                          setState(() => _showReasonError = false);
                        }
                      },
                    ),
                    if (_showReasonError)
                      Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(AppLocalizations.of(context)!.pleaseWriteTheReasonFirst,
                            style: TextStyle(
                                fontSize: 12.5, color: AppColors.error)),
                      ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: busy
                                ? null
                                : () => setState(() {
                              _rejecting = false;
                              _suspending = false;
                            }),
                            child: Text(AppLocalizations.of(context)!.back),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error),
                            onPressed: busy
                                ? null
                                : (_suspending ? _confirmSuspend : _confirmReject),
                            child: busy
                                ? const _Spinner()
                                : Text(_suspending ? AppLocalizations.of(context)!.confirmSuspension : AppLocalizations.of(context)!.confirmRejection),
                          ),
                        ),
                      ],
                    ),
                  ] else if (d.status == DoctorRequestStatus.approved)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error, width: 1.5),
                      ),
                      onPressed: busy
                          ? null
                          : () => setState(() {
                        _suspending = true;
                        _reason.clear();
                      }),
                      icon: const Icon(Icons.pause_circle_outline),
                      label: Text(AppLocalizations.of(context)!.suspendAccount),
                    )
                  else if (d.status == DoctorRequestStatus.suspended)
                      ElevatedButton.icon(
                        onPressed: busy ? null : _reactivate,
                        icon: busy ? const _Spinner() : const Icon(Icons.play_circle_outline),
                        label: Text(AppLocalizations.of(context)!.reactivate),
                      )
                    else
                      Row(
                        children: [
                          if (d.status == DoctorRequestStatus.pending) ...[
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.error,
                                  side: const BorderSide(
                                      color: AppColors.error, width: 1.5),
                                ),
                                onPressed: busy
                                    ? null
                                    : () => setState(() => _rejecting = true),
                                child: Text(AppLocalizations.of(context)!.reject),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: ElevatedButton(
                              onPressed: busy ? null : _approve,
                              child: busy
                                  ? const _Spinner()
                                  : Text(d.status == DoctorRequestStatus.rejected
                                  ? AppLocalizations.of(context)!.approveAfterReview
                                  : AppLocalizations.of(context)!.approve),
                            ),
                          ),
                        ],
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _row(String label, String? value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
            width: 100,
            child: Text(label, style: AppTextStyles.bodySecondary)),
        Expanded(
          child: Text(
            (value == null || value.isEmpty) ? AppLocalizations.of(context)!.notProvided : value,
            style: AppTextStyles.body,
          ),
        ),
      ],
    ),
  );
}

class _Spinner extends StatelessWidget {
  const _Spinner();
  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 22,
    height: 22,
    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
  );
}

class _CardImage extends StatelessWidget {
  const _CardImage({required this.url});
  final String? url;

  Widget _placeholder(String text) => Container(
    height: 150,
    width: double.infinity,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.badgeBorder),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.badge_outlined,
            size: 36, color: AppColors.textSecondary),
        const SizedBox(height: 6),
        Text(text, style: AppTextStyles.bodySecondary),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return _placeholder(AppLocalizations.of(context)!.noCardImageToShow);
    }
    final imageUrl = url!;
    return MouseRegion(
      cursor: SystemMouseCursors.zoomIn,
      child: GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => _ImageViewer(url: imageUrl),
        ),
        child: Stack(
          alignment: AlignmentDirectional.bottomStart,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                height: 220,
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    _placeholder(AppLocalizations.of(context)!.couldNotShowTheCard),
                loadingBuilder: (_, child, p) =>
                p == null ? child : _placeholder(AppLocalizations.of(context)!.loadingTheImage),
              ),
            ),
            Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.zoom_in, size: 16, color: Colors.white),
                  SizedBox(width: 4),
                  Text(AppLocalizations.of(context)!.tapToZoom,
                      style: TextStyle(fontSize: 12, color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageViewer extends StatelessWidget {
  const _ImageViewer({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 6,
              child: Center(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Text(
                      AppLocalizations.of(context)!.couldNotShowTheImage,
                      style: TextStyle(color: Colors.white)),
                  loadingBuilder: (_, child, p) => p == null
                      ? child
                      : const CircularProgressIndicator(color: Colors.white),
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: IconButton(
              tooltip: AppLocalizations.of(context)!.close,
              style: IconButton.styleFrom(backgroundColor: Colors.black54),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
