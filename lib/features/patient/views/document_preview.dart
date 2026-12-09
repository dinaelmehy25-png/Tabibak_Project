import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfx/pdfx.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/section_card.dart';
import '../models/medical_record_model.dart';
import '../../../l10n/app_localizations.dart';

class DocumentPreviewScreen extends StatelessWidget {
  const DocumentPreviewScreen({super.key, required this.record});

  final MedicalRecordModel record;

  @override
  Widget build(BuildContext context) {
    final path = record.filePath;
    final isSample = path == null;

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            AppTopBar(title: record.title),
            Expanded(
              child: path == null
                  ? _SamplePage(record: record)
                  : (record.fileType == RecordFileType.pdf ||
                          path.toLowerCase().endsWith('.pdf'))
                      ? _PdfBody(path: path)
                      : InteractiveViewer(
                          maxScale: 5,
                          child: Center(
                            child: Image.file(
                              File(path),
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Padding(
                                padding: EdgeInsets.all(24),
                                child: Text(
                                  AppLocalizations.of(context)!
                                      .couldNotDisplayTheFile,
                                  style: AppTextStyles.bodySecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  children: [
                    if (isSample)
                      Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                            AppLocalizations.of(context)!
                                .illustrativeDocumentPreview,
                            style: AppTextStyles.caption),
                      ),
                    ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(AppLocalizations.of(context)!.close),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A white "paper" with grey lines standing in for the document content.
class _SamplePage extends StatelessWidget {
  const _SamplePage({required this.record});

  final MedicalRecordModel record;

  @override
  Widget build(BuildContext context) {
    final isPdf = record.fileType == RecordFileType.pdf;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(isPdf ? '📄' : '🖼️',
                      style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(record.title,
                        style: AppTextStyles.body
                            .copyWith(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: AppColors.divider),
              const SizedBox(height: 12),
              // Grey bars = text lines of the document.
              for (final widthFactor in const [1.0, .9, .95, .6, 1.0, .85, .7])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: widthFactor,
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.offBackground,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
              if (!isPdf) ...[
                const SizedBox(height: 6),
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(Icons.image_outlined,
                        size: 48, color: AppColors.primary),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// عرض ملف PDF من مسار على الجهاز (zoom بالإصبعين + سكرول بين الصفحات).
class _PdfBody extends StatefulWidget {
  const _PdfBody({required this.path});
  final String path;

  @override
  State<_PdfBody> createState() => _PdfBodyState();
}

class _PdfBodyState extends State<_PdfBody> {
  late final PdfControllerPinch _controller = PdfControllerPinch(
    document: PdfDocument.openFile(widget.path),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PdfViewPinch(
      controller: _controller,
      builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
        options: const DefaultBuilderOptions(),
        documentLoaderBuilder: (_) =>
            const Center(child: CircularProgressIndicator()),
        pageLoaderBuilder: (_) =>
            const Center(child: CircularProgressIndicator()),
        errorBuilder: (_, __) => Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(AppLocalizations.of(context)!.couldNotDisplayTheFile,
                style: AppTextStyles.bodySecondary),
          ),
        ),
      ),
    );
  }
}
