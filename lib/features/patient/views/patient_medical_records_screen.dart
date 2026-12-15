import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/skeleton_list.dart';
import '../models/medical_record_model.dart';
import '../cubit/medical_record_logic/medical_record_cubit.dart';
import '../cubit/medical_record_logic/medical_record_state.dart'
    show MedicalRecordsState, MedicalRecordsStatus, RecordSort;
import 'patient_navigation.dart';
import '../../notifications/views/patient_notifications_screen.dart'
    show PatientPrescriptionView;
import '../../../l10n/app_localizations.dart';

/// السجل الطبي والتحاليل
class PatientMedicalRecordsScreen extends StatelessWidget {
  const PatientMedicalRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MedicalRecordsCubit()..load(),
      child: const _RecordsView(),
    );
  }
}

class _RecordsView extends StatefulWidget {
  const _RecordsView();

  @override
  State<_RecordsView> createState() => _RecordsViewState();
}

class _RecordsViewState extends State<_RecordsView> {
  bool _searching = false;

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    if (!_searching) context.read<MedicalRecordsCubit>().search('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            AppTopBar(
              title: AppLocalizations.of(context)!.medicalRecordAndTests,
              actions: [
                RoundIconButton(
                  icon: _searching ? Icons.close : Icons.search,
                  tooltip: AppLocalizations.of(context)!.search,
                  onPressed: _toggleSearch,
                ),
              ],
            ),
            Expanded(
              child: BlocBuilder<MedicalRecordsCubit, MedicalRecordsState>(
                builder: (context, state) => _body(context, state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, MedicalRecordsState state) {
    final cubit = context.read<MedicalRecordsCubit>();

    if (state.status == MedicalRecordsStatus.loading) {
      return const SkeletonList(count: 4, itemHeight: 140);
    }
    if (state.status == MedicalRecordsStatus.error) {
      return ErrorState(
        message: state.errorMessage ??
            AppLocalizations.of(context)!.anUnexpectedErrorOccurred,
        onRetry: cubit.load,
      );
    }

    final records = state.visible;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_searching) ...[
          TextField(
            autofocus: true,
            onChanged: cubit.search,
            decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.searchForADocument),
          ),
          const SizedBox(height: 12),
        ],
        _CategoryChips(selected: state.category, onSelected: cubit.setCategory),
        const SizedBox(height: 16),
        _UploadCard(
          uploading: state.uploading,
          onCamera: () => _upload(context, cubit.pickFromCamera),
          onDevice: () => _upload(context, cubit.pickFromDevice),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                  AppLocalizations.of(context)!.savedDocuments(records.length),
                  style: AppTextStyles.h2.copyWith(fontSize: 18)),
            ),
            _SortMenu(sort: state.sort, onSelected: cubit.setSort),
          ],
        ),
        const SizedBox(height: 12),
        if (records.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
                child: Text(AppLocalizations.of(context)!.noDocuments,
                    style: AppTextStyles.bodySecondary)),
          )
        else
          for (final r in records)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _RecordCard(
                record: r,
                onPreview: () => _preview(context, r),
                onShare: () => _openShareSheet(context, r),
                onDelete: () => _confirmDelete(context, r),
              ),
            ),
        const SizedBox(height: 4),
        const _PrivacyNote(),
      ],
    );
  }

  Future<void> _upload(
      BuildContext context, Future<String?> Function() pick) async {
    final message = await pick(); // success or error text
    if (message != null && context.mounted) AppToast.show(context, message);
  }

  Future<void> _confirmDelete(
      BuildContext context, MedicalRecordModel r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.deleteTheDocument),
        content: Text(AppLocalizations.of(context)!
            .willBePermanentlyDeletedFrom(r.title)),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: Text(AppLocalizations.of(context)!.cancel)),
          TextButton(
              onPressed: () => Get.back(result: true),
              child: Text(AppLocalizations.of(context)!.delete,
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<MedicalRecordsCubit>().delete(r.id);
      AppToast.show(context, AppLocalizations.of(context)!.documentDeleted);
    }
  }

  /// معاينة المستند: images open in a preview page. Sample records (no file)
  /// open an illustrative preview, like the design.
  void _preview(BuildContext context, MedicalRecordModel r) {
    final path = r.filePath;
    // مستند روشتة جاي من الدكتور (id = rx-<id>): يفتح الروشتة الحقيقية
    if (path == null && r.id.startsWith('rx-')) {
      PatientPrescriptionView.open(r.id.substring(3));
      return;
    }
    if (path == null) {
      PatientNavigation.openDocumentPreview(r);
      return;
    }
    if (!File(path).existsSync()) {
      AppToast.show(
          context, AppLocalizations.of(context)!.theFileNoLongerExists);
      return;
    }
    // PDF بيتعرض جوه DocumentPreviewScreen بـ pdfx، والصور زي ما هي
    PatientNavigation.openDocumentPreview(r);
  }

  /// مشاركة المستند: choose a doctor, or stop sharing.
  void _openShareSheet(BuildContext context, MedicalRecordModel r) {
    final cubit = context.read<MedicalRecordsCubit>();

    void pick(String? doctor) {
      Get.back(); // close the sheet
      cubit.share(r.id, doctor);
      AppToast.show(
        context,
        doctor == null
            ? AppLocalizations.of(context)!.sharingStopped
            : AppLocalizations.of(context)!.documentSharedWith(doctor),
      );
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      barrierColor: AppColors.overlay,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context)!.shareDocument,
                  style: AppTextStyles.h2.copyWith(fontSize: 22)),
              const SizedBox(height: 4),
              Text(AppLocalizations.of(context)!.chooseTheDoctorAllowedTo,
                  style: AppTextStyles.bodySecondary),
              const SizedBox(height: 16),
              if (MedicalRecordsCubit.shareDoctors.isEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                      AppLocalizations.of(context)!.noDoctorsAreAvailableTo,
                      style: AppTextStyles.bodySecondary),
                )
              else
                for (final doctor in MedicalRecordsCubit.shareDoctors)
                  _DoctorOption(
                    name: doctor,
                    selected: r.sharedWith == doctor,
                    onTap: () => pick(doctor),
                  ),
              Center(
                child: TextButton(
                  onPressed: () => pick(null),
                  child: Text(
                    AppLocalizations.of(context)!.stopSharing,
                    style: TextStyle(
                        fontFamily: AppTextStyles.fontAr,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Category chips ─────────────────────────

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});
  final RecordCategory? selected;
  final ValueChanged<RecordCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      _Chip(
          label: 'الكل',
          selected: selected == null,
          onTap: () => onSelected(null)),
      for (final c in RecordCategory.values)
        _Chip(
            label: '${c.emoji} ${c.chipLabel}',
            selected: selected == c,
            onTap: () => onSelected(c)),
    ];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: BorderSide(
            color: selected ? AppColors.primary : AppColors.fieldBorder),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radius)),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            child: Text(label,
                style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.primary)),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Upload card ─────────────────────────

class _UploadCard extends StatelessWidget {
  const _UploadCard({
    required this.uploading,
    required this.onCamera,
    required this.onDevice,
  });
  final bool uploading;
  final VoidCallback onCamera;
  final VoidCallback onDevice;

  @override
  Widget build(BuildContext context) {
    const buttonText = TextStyle(
        fontFamily: AppTextStyles.fontAr,
        fontSize: 15,
        fontWeight: FontWeight.w700);
    const buttonSize = Size(0, 48);

    return CustomPaint(
      painter: _DashedBorderPainter(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 1.5),
              ),
              child: uploading
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: AppColors.primary),
                    )
                  : const Icon(Icons.cloud_upload_outlined,
                      size: 34, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(
                uploading
                    ? AppLocalizations.of(context)!.uploadingTheFile
                    : AppLocalizations.of(context)!.tapHereToUploadA,
                textAlign: TextAlign.center,
                style: AppTextStyles.h3.copyWith(fontSize: 18)),
            const SizedBox(height: 4),
            Text(AppLocalizations.of(context)!.supportsPdfPngJpgFiles,
                textAlign: TextAlign.center, style: AppTextStyles.caption),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: uploading ? null : onCamera,
                  style: ElevatedButton.styleFrom(
                      minimumSize: buttonSize,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      textStyle: buttonText),
                  child: Text(AppLocalizations.of(context)!.takeAPhotoWithThe),
                ),
                OutlinedButton(
                  onPressed: uploading ? null : onDevice,
                  style: OutlinedButton.styleFrom(
                      minimumSize: buttonSize,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      backgroundColor: Colors.white,
                      textStyle: buttonText),
                  child: Text(AppLocalizations.of(context)!.chooseAFileFromThe),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dotted outline around the upload card (Flutter has no built-in dashed border).
class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(16)));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
}

// ───────────────────────── Sort menu ─────────────────────────

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.sort, required this.onSelected});
  final RecordSort sort;
  final ValueChanged<RecordSort> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<RecordSort>(
      initialValue: sort,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final s in RecordSort.values)
          PopupMenuItem(value: s, child: Text(s.label)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(sort.label, style: AppTextStyles.bodySecondary),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down,
                size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Document card ─────────────────────────

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.onPreview,
    required this.onShare,
    required this.onDelete,
  });
  final MedicalRecordModel record;
  final VoidCallback onPreview;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final r = record;
    return SectionCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TypeTile(type: r.fileType),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // اسم الملف ممكن يكون طويل من غير مسافات (زي اسم صورة
                    // من واتساب)، فبنسيبه سطرين بالكتير وبعدها نقط بدل ما
                    // يخرج بره الكارت.
                    Text(
                      r.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                          fontSize: 16,
                          height: 1.4,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text('${r.category.label} | ${_formatDate(r.date)}',
                        style: AppTextStyles.caption),
                    const SizedBox(height: 8),
                    _ShareChip(sharedWith: r.sharedWith),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onPreview,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    backgroundColor: Colors.white,
                    textStyle: const TextStyle(
                        fontFamily: AppTextStyles.fontAr,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                  ),
                  child: Text(AppLocalizations.of(context)!.previewDocument),
                ),
              ),
              IconButton(
                onPressed: onShare,
                icon:
                    const Icon(Icons.ios_share, color: AppColors.textSecondary),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({required this.type});
  final RecordFileType type;

  @override
  Widget build(BuildContext context) {
    final isPdf = type == RecordFileType.pdf;
    return Container(
      width: 60,
      height: 70,
      decoration: BoxDecoration(
        color: AppColors.offBackground,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(isPdf ? '📄' : '🖼️', style: const TextStyle(fontSize: 24)),
          Text(isPdf ? 'PDF' : 'IMG',
              style: AppTextStyles.badge.copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }
}

class _ShareChip extends StatelessWidget {
  const _ShareChip({this.sharedWith});
  final String? sharedWith;

  @override
  Widget build(BuildContext context) {
    final shared = sharedWith != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: shared ? AppColors.primarySoft : AppColors.offBackground,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Text(
        shared
            ? AppLocalizations.of(context)!.sharedWith(sharedWith!)
            : AppLocalizations.of(context)!.notSharedYet,
        style: AppTextStyles.badge.copyWith(
            fontSize: 12,
            color: shared ? AppColors.primary : AppColors.textSecondary),
      ),
    );
  }
}

/// One doctor row in the share sheet.
class _DoctorOption extends StatelessWidget {
  const _DoctorOption({
    required this.name,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.radius),
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.fieldBorder,
        width: selected ? 2 : 1,
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: selected ? AppColors.selectedTint : Colors.white,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.iconDisc,
                  child: Icon(Icons.person_outline, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(name,
                      style: AppTextStyles.body
                          .copyWith(fontWeight: FontWeight.w700)),
                ),
                if (selected)
                  const Icon(Icons.check_circle, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.lock_outline, size: 16, color: AppColors.primary),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context)!.allYourMedicalFilesAre,
            style: AppTextStyles.caption,
          ),
        ),
      ],
    );
  }
}

/// 05 أكتوبر 2026 (Western digits, Arabic month name – as in the design).
String _formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${DateFormat('MMMM', 'ar').format(d)} ${d.year}';
