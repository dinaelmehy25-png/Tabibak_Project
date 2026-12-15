import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdfx/pdfx.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/storage/hive_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../cubit/doctor_view_records_logic/doctor_view_records_cubit.dart';
import '../models/doctor_view_records/medical_document_model.dart';
import '../models/doctor_view_records/patient_brief_model.dart';
import '../models/e_prescription/prescription_model.dart';
import 'package:tabibak/core/widgets/empty_state.dart';

/// شاشة السجل الطبي للمريض (جهة الطبيب).
/// فتحها: `Get.to(() => MedicalRecordsScreen(patientId: id))`
class MedicalRecordsScreen extends StatelessWidget {
  const MedicalRecordsScreen({super.key, this.patientId = 'demo'});

  final String patientId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DoctorViewRecordsCubit()..load(patientId),
      child: const _MedicalRecordsView(),
    );
  }
}

class _MedicalRecordsView extends StatelessWidget {
  const _MedicalRecordsView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<DoctorViewRecordsCubit, DoctorViewRecordsState>(
      listenWhen: (p, c) => p.messageId != c.messageId && c.message != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(state.message!, textAlign: TextAlign.center),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.textPrimary,
            ),
          );
      },
      child: Directionality(
        textDirection: Directionality.of(context),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: AppBackground(
            child: BlocBuilder<DoctorViewRecordsCubit, DoctorViewRecordsState>(
              builder: (context, state) => switch (state.status) {
                RecordsStatus.initial || RecordsStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                RecordsStatus.failure => const Center(
                    child: Text('تعذّر تحميل السجل الطبي',
                        style: AppTextStyles.body),
                  ),
                RecordsStatus.loaded => _Content(state: state),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});

  final DoctorViewRecordsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DoctorViewRecordsCubit>();
    final patient = state.patient!;

    return Stack(
      children: [
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 12),
                      children: [
                        _header(),
                        _patientCard(patient, state.documents.length),
                        const SizedBox(height: 18),
                        _filters(cubit),
                        const SizedBox(height: 14),
                        if (state.visible.isEmpty)
                          const EmptyState(
                            title: 'مفيش مستندات في القسم ده',
                            message: 'المريض لسه مارفعلش أي مستند هنا.',
                            icon: Icons.folder_open_outlined,
                          )
                        else
                          ...state.visible.map(
                            (doc) => Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: _documentCard(doc, patient, cubit),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _bottomBar(cubit),
                ],
              ),
            ),
          ),
        ),
        if (state.viewer != null) _viewerOverlay(state.viewer!, patient, cubit),
      ],
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Row(
          children: [
            const RoundBackButton(),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'استعراض السجل الطبي للمريض',
                style: AppTextStyles.h2.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _patientCard(PatientBriefModel patient, int filesCount) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SectionCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppAvatar(
                    size: 48,
                    initials: patient.initials,
                    image: patient.photoBytes == null
                        ? null
                        : MemoryImage(patient.photoBytes!),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(patient.name,
                            style: AppTextStyles.body
                                .copyWith(fontWeight: FontWeight.w800)),
                        if (patient.age > 0 || patient.gender.trim().isNotEmpty)
                          Text(patient.ageGender,
                              style: AppTextStyles.bodySecondary
                                  .copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final c in patient.conditions)
                    _tag(c, AppColors.primarySoft, AppColors.primary),
                  for (final a in patient.allergies)
                    _tag('حساسيات: $a ⚠️', AppColors.error.withValues(alpha: .10),
                        AppColors.error,
                        border: AppColors.error),
                  _tag('$filesCount ملفات مرفوعة', AppColors.offBackground,
                      AppColors.textSecondary),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _filters(DoctorViewRecordsCubit cubit) {
    const tabs = [
      (DocCategory.lab, '🧪 التحاليل الطبية'),
      (DocCategory.rad, '🩻 الأشعة والتقارير'),
      (DocCategory.rx, '📄 الروشتات والزيارات السابقة'),
    ];
    return SizedBox(
      height: 44,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          for (final tab in tabs)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(tab.$2),
                selected: state.category == tab.$1,
                showCheckmark: false,
                onSelected: (_) => cubit.selectCategory(tab.$1),
                selectedColor: AppColors.primary,
                backgroundColor: Colors.white,
                labelStyle: AppTextStyles.caption.copyWith(
                  color: state.category == tab.$1
                      ? Colors.white
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                side: BorderSide(
                  color: state.category == tab.$1
                      ? AppColors.primary
                      : AppColors.fieldBorder,
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _documentCard(MedicalDocumentModel doc, PatientBriefModel patient,
      DoctorViewRecordsCubit cubit) {
    final isOpen = state.openId == doc.id;
    return SectionCard(
      selected: isOpen,
      borderColor: isOpen ? AppColors.primary : AppColors.fieldBorder,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            onTap: () => cubit.toggleOpen(doc.id),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isOpen
                          ? AppColors.primarySoft
                          : AppColors.offBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(doc.icon, style: const TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(doc.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 4),
                        Text('${doc.source} | بتاريخ ${doc.date}',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded),
                ],
              ),
            ),
          ),
          if (isOpen)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: StatusBadge(
                      doc.summary,
                      tone: doc.hasHighResult
                          ? BadgeTone.danger
                          : BadgeTone.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // ملف PDF: الضغط على المعاينة بيفتح الملف نفسه في العارض
                  // المكبر (الصور زي ما هي، مفيش أي onTap عليها).
                  GestureDetector(
                    onTap: _isPdfDocument(doc)
                        ? () => cubit.openViewer(doc)
                        : null,
                    child: SizedBox(
                      height: (doc.kind == DocKind.xray && doc.imageUrl == null)
                          ? 220
                          : 300,
                      child: (doc.kind == DocKind.xray && doc.imageUrl == null)
                          ? const _XrayPreview()
                          : _DocViewer(document: doc, patient: patient),
                    ),
                  ),
                  const SizedBox(height: 8),
                  CustomButton(
                    label: 'فتح في العارض المكبر',
                    icon: Icons.visibility_outlined,
                    variant: ButtonVariant.outline,
                    onPressed: () => cubit.openViewer(doc),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// شريط سفلي فيه زرار حفظ ملاحظات/معلومات المريض بس (مفيش أي تنقّل).
  Widget _bottomBar(DoctorViewRecordsCubit cubit) =>
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: AppColors.divider)),
          boxShadow: [
            BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: .1),
                blurRadius: 18,
                offset: const Offset(0, -5)),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: CustomButton(
              label: 'حفظ',
              icon: Icons.save_outlined,
              // الحفظ بس: بيحفظ الملاحظات في Hive ويبعتها للسجل المشترك
              // (saveNotes بتطلع رسالة «تم حفظ الملاحظات» أو «تعذّر الحفظ»
              // والـ BlocListener في الشاشة بيعرضها). مفيش أي انتقال لشاشة تانية.
              onPressed: () => cubit.saveNotes(),
            ),
          ),
        ),
      );

  Widget _viewerOverlay(MedicalDocumentModel doc, PatientBriefModel patient,
          DoctorViewRecordsCubit cubit) =>
      Positioned.fill(
        child: Material(
          color: Colors.black.withValues(alpha: .9),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: _FullViewer(
                  key: ValueKey(doc.id),
                  document: doc,
                  patient: patient,
                  onClose: cubit.closeViewer,
                ),
              ),
            ),
          ),
        ),
      );

  Widget _tag(String text, Color bg, Color fg, {Color? border}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(30),
          border: border == null ? null : Border.all(color: border),
        ),
        child: Text(text,
            style: AppTextStyles.caption
                .copyWith(color: fg, fontWeight: FontWeight.w700)),
      );
}

// ───────────────────────── Viewer widgets (UI only) ─────────────────────────

class _DocViewer extends StatelessWidget {
  const _DocViewer({required this.document, required this.patient});
  final MedicalDocumentModel document;
  final PatientBriefModel patient;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
            color: const Color(0xFFE5EEEF),
            borderRadius: BorderRadius.circular(10)),
        child: SingleChildScrollView(
          child: Center(
            child: SizedBox(
                width: 300,
                height: 410,
                child: _Paper(document: document, patient: patient)),
          ),
        ),
      );
}

class _FullViewer extends StatefulWidget {
  const _FullViewer({
    super.key,
    required this.document,
    required this.patient,
    required this.onClose,
  });
  final MedicalDocumentModel document;
  final PatientBriefModel patient;
  final VoidCallback onClose;

  @override
  State<_FullViewer> createState() => _FullViewerState();
}

class _FullViewerState extends State<_FullViewer> {
  double rotation = 0; // UI-only state (degrees)

  /// ملف PDF حقيقي؟ ساعتها بنعرض الملف نفسه بـ pdfx بدل صورة أول صفحة.
  bool get _isPdf => _isPdfDocument(widget.document);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.document.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800)),
                        Text(
                            '${widget.document.source} · ${widget.document.date}',
                            style: AppTextStyles.caption
                                .copyWith(color: Colors.white70)),
                      ]),
                ),
                IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close, color: Colors.white)),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _isPdf
                  // ملف PDF: العارض الحقيقي (كل الصفحات + تكبير + تنزيل)
                  ? _PdfDocumentView(
                      key: ValueKey(widget.document.id),
                      url: widget.document.fileUrl!,
                      fileName: _pdfFileName(widget.document),
                    )
                  : Container(
                      color: const Color(0xFFE5EEEF),
                      width: double.infinity,
                      child: InteractiveViewer(
                        minScale: .5,
                        maxScale: 3,
                        child: Center(
                          child: Transform.rotate(
                            angle: rotation * math.pi / 180,
                            child: SizedBox(
                              width: 300,
                              height: widget.document.kind == DocKind.xray
                                  ? 340
                                  : 410,
                              child: _Paper(
                                  document: widget.document,
                                  patient: widget.patient),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            // زراير الدوران للصور بس؛ الـ PDF بيتكبّر ويتنقّل بين الصفحات بنفسه
            if (!_isPdf)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                      onPressed: () => setState(() => rotation -= 90),
                      icon: const Icon(Icons.rotate_left, color: Colors.white)),
                  IconButton(
                      onPressed: () => setState(() => rotation += 90),
                      icon: const Icon(Icons.rotate_right, color: Colors.white)),
                ],
              ),
          ],
        ),
      );
}

class _Paper extends StatelessWidget {
  const _Paper({required this.document, required this.patient});
  final MedicalDocumentModel document;
  final PatientBriefModel patient;

  @override
  Widget build(BuildContext context) {
    final url = document.imageUrl;
    if (url != null) {
      return ColoredBox(
        color: Colors.white,
        child: Image.network(
          url,
          fit: BoxFit.contain,
          loadingBuilder: (_, child, p) => p == null
              ? child
              : const Center(child: CircularProgressIndicator()),
          errorBuilder: (_, __, ___) => const Center(
              child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('تعذّر عرض الملف', textAlign: TextAlign.center),
          )),
        ),
      );
    }
    if (document.kind == DocKind.xray) {
      return const ColoredBox(
          color: Color(0xFF080C0E), child: CustomPaint(painter: _XrayPainter()));
    }
    if (document.kind == DocKind.rx) {
      // الروشتة الحقيقية: بنقراها من box الروشتات بالـ id اللي جاي مع
      // المستند (rx-<id>)، فبتتعرض بنفس محتواها اللي الدكتور كتبه.
      final rx = _prescriptionOf(document.rxId);
      if (rx != null) return _RxPaper(rx: rx, document: document);
      // مفيش روشتة محفوظة على الجهاز: بيانات المستند الحقيقية بس، من غير
      // أي روشتة أو اسم دكتور وهمي.
      return Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(document.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13)),
            const SizedBox(height: 4),
            Text('${document.source} · ${document.date}',
                style: const TextStyle(
                    fontSize: 9, color: AppColors.textSecondary)),
            const Divider(color: AppColors.primary, thickness: 2),
            Text('المريض: ${patient.name}',
                style: const TextStyle(
                    fontSize: 9, color: AppColors.textSecondary)),
            const Spacer(),
            const Center(
              child: Text('الروشتة مش متاحة للعرض',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ),
            const Spacer(),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(10),
      color: Colors.white,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          // Expanded: اسم المعمل الطويل يتقصّر بدل ما يزق التاريخ بره الكارت.
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(document.lab ?? document.source,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w800)),
              const Text('تقرير نتائج تحاليل',
                  style: TextStyle(fontSize: 9, color: AppColors.textSecondary)),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('تاريخ العينة',
                style: TextStyle(fontSize: 9, color: AppColors.textSecondary)),
            Text(document.date,
                style: const TextStyle(fontSize: 9, color: AppColors.textPrimary)),
          ]),
        ]),
        const Divider(color: AppColors.primary, thickness: 2),
        Text('المريض: ${patient.name} · ${patient.ageGender}',
            style: const TextStyle(fontSize: 8, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        const Row(children: [
          Expanded(child: _TableHeader('Test')),
          Expanded(child: _TableHeader('Result')),
          Expanded(child: _TableHeader('Unit')),
          Expanded(child: _TableHeader('Reference')),
        ]),
        for (final row in document.rows)
          Container(
            color: row.high
                ? AppColors.error.withValues(alpha: .10)
                : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Expanded(child: _PaperText(row.test)),
              Expanded(
                  child: _PaperText('${row.result}${row.high ? ' H' : ''}',
                      color: row.high ? AppColors.error : AppColors.textPrimary,
                      bold: true)),
              Expanded(child: _PaperText(row.unit)),
              Expanded(child: _PaperText(row.ref)),
            ]),
          ),
        const Spacer(),
        const Text('H = أعلى من المعدل الطبيعي · نموذج تجريبي للعرض',
            style: TextStyle(fontSize: 7, color: AppColors.textDisabled)),
      ]),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.primary,
        padding: const EdgeInsets.all(4),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white, fontSize: 7, fontWeight: FontWeight.w700)),
      );
}

class _PaperText extends StatelessWidget {
  const _PaperText(this.text,
      {this.color = AppColors.textSecondary, this.bold = false});
  final String text;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Text(text,
            textDirection: TextDirection.ltr,
            style: TextStyle(
                fontSize: 7,
                color: color,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
      );
}

// ───────────────────────── PDF viewer (pdfx) ─────────────────────────

/// هل المستند ملف PDF حقيقي (مش صورة)؟ بنشوف `isPdf` من الموديل وكمان امتداد
/// الرابط، لأن روابط التخزين ساعات بتيجي بباراميترات بعد `.pdf` (?alt=media…).
bool _isPdfDocument(MedicalDocumentModel doc) {
  final u = doc.fileUrl;
  if (u == null || u.isEmpty) return false;
  if (doc.isPdf) return true;
  final clean = u.split('?').first.split('#').first.trim().toLowerCase();
  return clean.endsWith('.pdf');
}

/// اسم الملف اللي هيظهر في نافذة الحفظ على الجهاز.
String _pdfFileName(MedicalDocumentModel doc) {
  var name = '';
  try {
    final segments = Uri.parse(doc.fileUrl ?? '').pathSegments;
    name = segments.isEmpty ? '' : Uri.decodeComponent(segments.last);
  } catch (_) {
    name = '';
  }
  if (name.toLowerCase().endsWith('.pdf') && name.length > 4) return name;
  final t = doc.title.trim();
  return t.isEmpty ? 'ملف-طبي.pdf' : '$t.pdf';
}

/// عارض PDF حقيقي بـ pdfx: بينزّل الملف من الرابط ويفتحه كامل — كل الصفحات
/// بالسكرول، تكبير بالإصبعين، وزرار «تنزيل» بيحفظ نسخة على الجهاز.
class _PdfDocumentView extends StatefulWidget {
  const _PdfDocumentView({
    super.key,
    required this.url,
    required this.fileName,
  });

  final String url;
  final String fileName;

  @override
  State<_PdfDocumentView> createState() => _PdfDocumentViewState();
}

class _PdfDocumentViewState extends State<_PdfDocumentView> {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 60),
  ));

  Uint8List? _bytes;
  PdfControllerPinch? _controller;
  String? _error;
  double _progress = 0;
  int _page = 1;
  int _pages = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// تنزيل الملف مرة واحدة، وبعد كده بنفتحه كـ PDF من البايتات.
  Future<void> _load() async {
    setState(() {
      _error = null;
      _progress = 0;
    });
    try {
      final res = await _dio.get<List<int>>(
        widget.url,
        options: Options(responseType: ResponseType.bytes),
        onReceiveProgress: (received, total) {
          if (!mounted || total <= 0) return;
          setState(() => _progress = received / total);
        },
      );
      final data = res.data;
      if (data == null || data.isEmpty) throw StateError('empty pdf');
      final bytes = Uint8List.fromList(data);
      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _controller = PdfControllerPinch(document: PdfDocument.openData(bytes));
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'تعذّر تحميل ملف الـ PDF');
    }
  }

  /// تنزيل نسخة من الملف على جهاز الدكتور (نافذة حفظ النظام).
  Future<void> _save() async {
    final bytes = _bytes;
    if (bytes == null || _saving) return;
    setState(() => _saving = true);
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'حفظ ملف الـ PDF',
        fileName: widget.fileName,
        bytes: bytes,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          path == null ? 'تم إلغاء الحفظ' : 'تم حفظ الملف على الجهاز',
          textAlign: TextAlign.center,
        ),
        behavior: SnackBarBehavior.floating,
      ));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('تعذّر حفظ الملف', textAlign: TextAlign.center),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySecondary
                      .copyWith(color: Colors.white)),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text('إعادة المحاولة',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }
    if (controller == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: Colors.white),
            const SizedBox(height: 12),
            Text(
              _progress > 0
                  ? 'جاري تحميل الملف… ${(_progress * 100).round()}%'
                  : 'جاري تحميل الملف…',
              style: AppTextStyles.caption.copyWith(color: Colors.white70),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        Row(
          children: [
            if (_pages > 0)
              Text('صفحة $_page من $_pages',
                  style: AppTextStyles.caption.copyWith(color: Colors.white70)),
            const Spacer(),
            TextButton.icon(
              onPressed: _saving ? null : _save,
              icon: Icon(Icons.download_rounded,
                  size: 18, color: _saving ? Colors.white38 : Colors.white),
              label: Text(
                _saving ? 'جاري الحفظ…' : 'تنزيل',
                style: TextStyle(
                    color: _saving ? Colors.white38 : Colors.white,
                    fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: PdfViewPinch(
            controller: controller,
            onDocumentLoaded: (doc) {
              if (!mounted) return;
              setState(() => _pages = doc.pagesCount);
            },
            onPageChanged: (page) {
              if (!mounted) return;
              setState(() => _page = page);
            },
            backgroundDecoration: const BoxDecoration(color: Color(0xFF11161A)),
            builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
              options: const DefaultBuilderOptions(),
              documentLoaderBuilder: (_) => const Center(
                  child: CircularProgressIndicator(color: Colors.white)),
              pageLoaderBuilder: (_) => const Center(
                  child: CircularProgressIndicator(color: Colors.white)),
              errorBuilder: (_, __) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'تعذّر عرض ملف الـ PDF',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _XrayPreview extends StatelessWidget {
  const _XrayPreview();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: const ColoredBox(
        color: Color(0xFF080C0E),
        child: SizedBox.expand(
          child: CustomPaint(painter: _XrayPainter()),
        ),
      ),
    );
  }
}

class _XrayPainter extends CustomPainter {
  const _XrayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 340);
    final bodyPaint = Paint()..color = const Color(0xFF1A2227);
    final body = Path()
      ..moveTo(20, 340)
      ..lineTo(30, 230)
      ..cubicTo(40, 160, 80, 120, 150, 112)
      ..cubicTo(220, 120, 262, 160, 272, 230)
      ..lineTo(282, 340)
      ..close();
    canvas.drawPath(body, bodyPaint);
    final lungPaint = Paint()
      ..shader = const RadialGradient(
              colors: [Color(0xFF38424A), Color(0xFF161D22)])
          .createShader(const Rect.fromLTWH(40, 55, 220, 255));
    final left = Path()
      ..moveTo(142, 60)
      ..cubicTo(96, 62, 52, 96, 46, 170)
      ..cubicTo(42, 230, 66, 292, 112, 304)
      ..cubicTo(134, 308, 144, 292, 144, 270)
      ..close();
    final right = Path()
      ..moveTo(158, 60)
      ..cubicTo(204, 62, 248, 96, 254, 170)
      ..cubicTo(258, 230, 234, 292, 188, 304)
      ..cubicTo(166, 308, 156, 292, 156, 270)
      ..close();
    canvas.drawPath(left, lungPaint);
    canvas.drawPath(right, lungPaint);
    final ribs = Paint()
      ..color = const Color(0xFF9AA5AB).withValues(alpha: .32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (var i = 0; i < 7; i++) {
      final y = 100 + i * 24.0;
      canvas.drawPath(
          Path()
            ..moveTo(148, y - 6)
            ..cubicTo(110, y - 24, 70, y - 16, 52, y + 22),
          ribs);
      canvas.drawPath(
          Path()
            ..moveTo(152, y - 6)
            ..cubicTo(190, y - 24, 230, y - 16, 248, y + 22),
          ribs);
    }
    canvas.drawLine(
        const Offset(150, 40),
        const Offset(150, 330),
        Paint()
          ..color = const Color(0xFFC4CBD0).withValues(alpha: .4)
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round);
    final clavicle = Paint()
      ..color = const Color(0xFFD3D9DC).withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        Path()
          ..moveTo(56, 98)
          ..cubicTo(90, 84, 124, 92, 146, 106),
        clavicle);
    canvas.drawPath(
        Path()
          ..moveTo(244, 98)
          ..cubicTo(210, 84, 176, 92, 154, 106),
        clavicle);
    canvas.drawOval(
        Rect.fromCenter(
            center: const Offset(178, 232), width: 88, height: 112),
        Paint()..color = const Color(0x887D888F));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _XrayPainter oldDelegate) => false;
}

/// الروشتة الحقيقية من box الروشتات بالـ id، أو null لو مش محفوظة على الجهاز.
PrescriptionModel? _prescriptionOf(String? rxId) {
  final id = rxId?.trim() ?? '';
  if (id.isEmpty) return null;
  try {
    final raw = HiveService.box(HiveService.prescriptions).get('rx:$id');
    if (raw is Map) {
      return PrescriptionModel.fromMap(Map<String, dynamic>.from(raw));
    }
  } catch (_) {}
  return null;
}

/// ورقة الروشتة زي ما الدكتور كتبها بالظبط: الدكتور، الأدوية بجرعاتها،
/// التحاليل المطلوبة، وتعليمات الطبيب. مفيش أي محتوى وهمي فيها.
class _RxPaper extends StatelessWidget {
  const _RxPaper({required this.rx, required this.document});

  final PrescriptionModel rx;
  final MedicalDocumentModel document;

  @override
  Widget build(BuildContext context) {
    final meds = rx.namedMedicines;
    final tests = rx.selectedTests;
    const muted =
        TextStyle(fontSize: 8.5, color: AppColors.textSecondary);
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          rx.doctorName.trim().isEmpty
                              ? document.source
                              : rx.doctorName,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13)),
                      if (rx.doctorTitle.trim().isNotEmpty)
                        Text(rx.doctorTitle, style: muted),
                    ],
                  ),
                ),
                const Text('طبيبك',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
              ],
            ),
            const Divider(color: AppColors.primary, thickness: 2),
            Text('المريض: ${rx.patientName} · ${rx.patientAge} سنة',
                style: muted),
            Text('التاريخ: ${rx.dateLabel}', style: muted),
            const SizedBox(height: 8),
            const Text('℞',
                style: TextStyle(fontSize: 22, color: AppColors.primary)),
            for (var i = 0; i < meds.length; i++) ...[
              Text('${i + 1}. ${meds[i].name}',
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800)),
              Text(
                [
                  if (meds[i].frequency.trim().isNotEmpty) meds[i].frequency,
                  meds[i].durationLabel,
                  if (meds[i].meal.trim().isNotEmpty) meds[i].meal,
                  if (meds[i].notes.trim().isNotEmpty) meds[i].notes,
                ].join(' · '),
                style: muted,
              ),
              const SizedBox(height: 6),
            ],
            if (tests.isNotEmpty) ...[
              const Divider(color: AppColors.divider),
              const Text('المطلوب من تحاليل وأشعة',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 10)),
              for (final t in tests) Text('• ${t.label}', style: muted),
            ],
            if (rx.advice.trim().isNotEmpty) ...[
              const Divider(color: AppColors.divider),
              const Text('تعليمات الطبيب',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 10)),
              Text(rx.advice,
                  style: const TextStyle(
                      fontSize: 9,
                      height: 1.5,
                      color: AppColors.textPrimary)),
            ],
          ],
        ),
      ),
    );
  }
}
