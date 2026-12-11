import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabibak/features/doctor/cubit/e_prescription_logic/prescription_cubit.dart';
import 'package:tabibak/features/doctor/models/e_prescription/prescription_model.dart';
import 'package:tabibak/features/doctor/models/pharmacy/drug_model.dart';
import 'package:tabibak/features/doctor/views/pharmacy_catalog_screen.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../l10n/app_localizations.dart';


/// شاشة إنشاء روشتة إلكترونية.
/// فتحها: `Get.to(() => ElectronicPrescriptionScreen(patientId: id, diagnosis: '...'))`
class ElectronicPrescriptionScreen extends StatelessWidget {
  const ElectronicPrescriptionScreen({
    super.key,
    this.patientId = 'demo',
    this.doctorId = 'me',
    this.diagnosis,
    this.patientName,
    this.patientAge,
  });

  final String patientId;
  final String doctorId;
  final String? diagnosis;

  /// اسم/عمر المريض من شاشة الكشف (بيتعرضوا لو مفيش سجل طبي مخزّن).
  final String? patientName;
  final int? patientAge;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PrescriptionCubit()
        ..load(
          patientId: patientId,
          doctorId: doctorId,
          diagnosis: diagnosis,
          patientName: patientName,
          patientAge: patientAge,
        ),
      child: const _PrescriptionView(),
    );
  }
}

class _PrescriptionView extends StatefulWidget {
  const _PrescriptionView();

  @override
  State<_PrescriptionView> createState() => _PrescriptionViewState();
}

class _PrescriptionViewState extends State<_PrescriptionView> {
  // UI-only state: the preview sheet and the "custom test" text box.
  final _customTest = TextEditingController();
  bool _showPreview = false;

  PrescriptionCubit get _cubit => context.read<PrescriptionCubit>();

  @override
  void dispose() {
    _customTest.dispose();
    super.dispose();
  }

  void _addCustomTest() {
    _cubit.addTest(_customTest.text);
    _customTest.clear();
  }

  Future<void> _openCatalog() async {
    final picked = await Navigator.of(context).push<List<DrugModel>>(
      MaterialPageRoute(builder: (_) => const MedicineGuideScreen()),
    );
    if (!mounted || picked == null || picked.isEmpty) return;
    for (final d in picked) {
      _cubit.addMedicine();
      final id = _cubit.state.prescription!.nextMedicineId - 1;
      _cubit.editMedicine(id, (m) => m.copyWith(name: d.displayName));
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocListener<PrescriptionCubit, PrescriptionState>(
      listenWhen: (p, c) => p.messageId != c.messageId && c.message != null,
      listener: (context, state) => AppToast.show(context, state.message!),
      child: Directionality(
        textDirection: Directionality.of(context),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: BlocBuilder<PrescriptionCubit, PrescriptionState>(
              builder: (context, state) => switch (state.status) {
                PrescriptionLoadStatus.initial ||
                PrescriptionLoadStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                PrescriptionLoadStatus.failure => Center(
                    child: Text(AppLocalizations.of(context)!.couldNotLoadThePrescription, style: AppTextStyles.body),
                  ),
                PrescriptionLoadStatus.ready => _content(state.prescription!),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(PrescriptionModel rx) {
    return Stack(
      children: [
        const Positioned.fill(child: _PrescriptionBackground()),
        Column(
          children: [
            _appBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 18),
                children: [
                  _patientCard(rx),
                  // After sending, the form is locked until "تعديل".
                  AbsorbPointer(
                    absorbing: rx.isSent,
                    child: Opacity(
                      opacity: rx.isSent ? .6 : 1,
                      child: Column(
                        children: [
                          _medicineSection(rx),
                          _testsSection(rx),
                          _adviceSection(rx),
                        ],
                      ),
                    ),
                  ),
                  _signatureSection(rx),
                ],
              ),
            ),
            _bottomActions(rx),
          ],
        ),
        if (_showPreview) _previewOverlay(rx),
      ],
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────
  Widget _appBar() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            const RoundBackButton(),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.createAnEPrescription,
                style: AppTextStyles.h2.copyWith(color: AppColors.primary),
              ),
            ),
            RoundIconButton(
              icon: Icons.print_outlined,
              tooltip: AppLocalizations.of(context)!.previewPrescription,
              onPressed: () => setState(() => _showPreview = true),
            ),
          ],
        ),
      );

  Widget _patientCard(PrescriptionModel rx) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppAvatar(size: 46, initials: rx.patientInitials),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rx.patientName, style: AppTextStyles.h3),
                      const SizedBox(height: 3),
                      Text(
                        rx.ageLabel,
                        style: AppTextStyles.bodySecondary
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.offBackground,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      rx.dateLabel,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
            if (rx.diagnosis.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyles.bodySecondary
                        .copyWith(color: AppColors.accent),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context)!.diagnosis,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: rx.diagnosis),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );

  Widget _section({
    required String title,
    required Widget child,
    Widget? trailing,
  }) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppTextStyles.h3)),
                if (trailing != null) trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );

  // ── Medicines ───────────────────────────────────────────────────────────
  Widget _medicineSection(PrescriptionModel rx) => _section(
        title: AppLocalizations.of(context)!.selectedMedicines(rx.medicines.length),
        trailing: TextButton.icon(
          // TODO: open the pharmacy catalog and add the chosen medicine
          // with _cubit.addMedicine() + editMedicine(...name).
          onPressed: _openCatalog,
          icon: const Icon(Icons.search, size: 18),
          label: Text(AppLocalizations.of(context)!.medicineCatalog, style: AppTextStyles.caption),
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        ),
        child: Column(
          children: [
            if (rx.medicines.isEmpty)
              _InlineEmptyState(
                icon: Icons.medication_outlined,
                title: AppLocalizations.of(context)!.noMedicinesInThePrescription,
                subtitle: AppLocalizations.of(context)!.addAMedicineOrSearch,
              ),
            for (var i = 0; i < rx.medicines.length; i++)
              _medicineCard(i, rx.medicines[i]),
            const SizedBox(height: 10),
            CustomButton(
              label: AppLocalizations.of(context)!.addAnotherMedicine,
              icon: Icons.add,
              variant: ButtonVariant.outline,
              height: 48,
              onPressed: _cubit.addMedicine,
            ),
          ],
        ),
      );

  InputDecoration _inputDecoration(String label) => InputDecoration(
        labelText: label,
        labelStyle:
            AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          borderSide: const BorderSide(color: AppColors.fieldBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      );

  Widget _medicineCard(int index, MedicineItemModel m) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: AppColors.primarySoft,
                  child: Text(
                    '${index + 1}',
                    style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    key: ValueKey('medicine-name-${m.id}'),
                    initialValue: m.name,
                    style: AppTextStyles.body,
                    decoration: _inputDecoration(AppLocalizations.of(context)!.medicineName),
                    onChanged: (v) =>
                        _cubit.editMedicine(m.id, (old) => old.copyWith(name: v)),
                  ),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context)!.deleteMedicine,
                  onPressed: () => _cubit.removeMedicine(m.id),
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: m.frequency,
              isExpanded: true,
              decoration: _inputDecoration(AppLocalizations.of(context)!.timesPerDay),
              style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
              items: [
                for (final f in PrescriptionOptions.frequencies)
                  DropdownMenuItem(value: f, child: Text(f)),
              ],
              onChanged: (v) {
                if (v != null) {
                  _cubit.editMedicine(m.id, (old) => old.copyWith(frequency: v));
                }
              },
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(AppLocalizations.of(context)!.treatmentDuration, style: AppTextStyles.bodySecondary),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                IconButton.outlined(
                  onPressed: m.days <= 1
                      ? null
                      : () => _cubit.editMedicine(
                          m.id, (old) => old.copyWith(days: old.days - 1)),
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: Text(
                      m.durationLabel,
                      style: AppTextStyles.body.copyWith(
                          color: AppColors.primary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                IconButton.outlined(
                  onPressed: m.days >= PrescriptionOptions.maxDays
                      ? null
                      : () => _cubit.editMedicine(
                          m.id, (old) => old.copyWith(days: old.days + 1)),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(AppLocalizations.of(context)!.instructionsWithFood, style: AppTextStyles.bodySecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final meal in PrescriptionOptions.meals)
                  ChoiceChip(
                    label: Text(meal),
                    selected: m.meal == meal,
                    onSelected: (_) => _cubit.editMedicine(
                        m.id, (old) => old.copyWith(meal: meal)),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    labelStyle: AppTextStyles.caption.copyWith(
                        color: m.meal == meal
                            ? Colors.white
                            : AppColors.textPrimary),
                    side: BorderSide(
                        color: m.meal == meal
                            ? AppColors.primary
                            : AppColors.divider),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: ValueKey('medicine-notes-${m.id}'),
              initialValue: m.notes,
              style: AppTextStyles.bodySecondary,
              decoration: _inputDecoration(AppLocalizations.of(context)!.notes),
              onChanged: (v) =>
                  _cubit.editMedicine(m.id, (old) => old.copyWith(notes: v)),
            ),
          ],
        ),
      );

  // ── Tests ───────────────────────────────────────────────────────────────
  Widget _testsSection(PrescriptionModel rx) {
    final selected = rx.selectedTests.length;
    return _section(
      title: AppLocalizations.of(context)!.requiredTestsAndScansOptional,
      trailing: selected == 0
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(AppLocalizations.of(context)!.selected2(selected),
                  style:
                      AppTextStyles.caption.copyWith(color: AppColors.primary)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in rx.tests)
                FilterChip(
                  label: Text(t.label),
                  selected: t.selected,
                  onSelected: (v) => _cubit.setTest(t.label, v),
                  selectedColor: AppColors.primarySoft,
                  checkmarkColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                      color: t.selected ? AppColors.primary : AppColors.divider),
                  labelStyle: AppTextStyles.caption.copyWith(
                      color:
                          t.selected ? AppColors.primary : AppColors.textPrimary),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customTest,
                  style: AppTextStyles.body,
                  decoration: _inputDecoration('').copyWith(
                    labelText: null,
                    hintText: AppLocalizations.of(context)!.enterAnotherTestOrScan,
                  ),
                  onSubmitted: (_) => _addCustomTest(),
                ),
              ),
              const SizedBox(width: 8),
              CustomButton(
                label: AppLocalizations.of(context)!.add,
                onPressed: _addCustomTest,
                expanded: false,
                height: 48,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Advice / signature ──────────────────────────────────────────────────
  Widget _adviceSection(PrescriptionModel rx) => _section(
        title: AppLocalizations.of(context)!.doctorSInstructions,
        trailing: Text(
          '${rx.advice.length} / ${PrescriptionOptions.maxAdviceLength}',
          style:
              AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
        child: TextFormField(
          initialValue: rx.advice,
          maxLength: PrescriptionOptions.maxAdviceLength,
          minLines: 3,
          maxLines: 5,
          style: AppTextStyles.body,
          decoration: _inputDecoration(AppLocalizations.of(context)!.doctorSInstructions).copyWith(
            hintText: AppLocalizations.of(context)!.writeAdviceAndInstructionsFor,
            counterText: '',
          ),
          onChanged: _cubit.setAdvice,
        ),
      );

  Widget _signatureSection(PrescriptionModel rx) => _section(
        title: AppLocalizations.of(context)!.digitalSignature,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.badgeBorder),
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primary, width: 1.4),
                        borderRadius: BorderRadius.circular(AppTheme.radius),
                      ),
                      child: Column(
                        children: [
                          Text(rx.doctorName, style: AppTextStyles.body),
                          Text(
                            rx.doctorTitle,
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.draw_outlined,
                        size: 38, color: AppColors.primary),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                AppLocalizations.of(context)!.theStampAndSignatureAppear,
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );

  // ── Bottom bar ──────────────────────────────────────────────────────────
  Widget _bottomActions(PrescriptionModel rx) => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: AppColors.divider)),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: .08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomButton(
              label: AppLocalizations.of(context)!.previewPrescriptionLayout,
              icon: Icons.visibility_outlined,
              variant: ButtonVariant.outline,
              height: 46,
              onPressed: () => setState(() => _showPreview = true),
            ),
            const SizedBox(height: 8),
            if (rx.isSent)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.prescriptionSavedForPatient(rx.patientName),
                        style: AppTextStyles.bodySecondary
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                    TextButton(
                      onPressed: _cubit.reopen,
                      child: Text(AppLocalizations.of(context)!.edit),
                    ),
                  ],
                ),
              )
            else
              CustomButton(
                label: rx.canSend
                    ? AppLocalizations.of(context)!.saveAndSendThePrescription
                    : AppLocalizations.of(context)!.addAtLeastOneMedicine,
                icon: Icons.send_rounded,
                onPressed: rx.canSend ? _cubit.send : null,
                height: 52,
              ),
          ],
        ),
      );

  // ── Preview sheet ───────────────────────────────────────────────────────
  Widget _previewOverlay(PrescriptionModel rx) {
    final medicines = rx.namedMedicines;
    final tests = rx.selectedTests;
    return Positioned.fill(
      child: Material(
        color: AppColors.overlay,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            width: double.infinity,
            height: MediaQuery.of(context).size.height * .88,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text(AppLocalizations.of(context)!.previewPrescription, style: AppTextStyles.h2)),
                    IconButton(
                      onPressed: () => setState(() => _showPreview = false),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: AppColors.divider),
                        borderRadius: BorderRadius.circular(AppTheme.radius),
                      ),
                      child: DefaultTextStyle(
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.textPrimary),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(rx.doctorName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.h3),
                                      Text(
                                        rx.doctorTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.caption.copyWith(
                                            color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(AppLocalizations.of(context)!.appName,
                                    style: AppTextStyles.h1
                                        .copyWith(color: AppColors.primary)),
                              ],
                            ),
                            const Divider(
                                height: 24,
                                thickness: 2,
                                color: AppColors.primary),
                            _previewLine(AppLocalizations.of(context)!.patient, rx.patientName),
                            _previewLine(AppLocalizations.of(context)!.age2, rx.ageLabel),
                            _previewLine(AppLocalizations.of(context)!.date, rx.dateLabel),
                            if (rx.diagnosis.isNotEmpty)
                              _previewLine(AppLocalizations.of(context)!.diagnosis2, rx.diagnosis),
                            const SizedBox(height: 18),
                            Text('℞',
                                textDirection: TextDirection.ltr,
                                style: AppTextStyles.h1
                                    .copyWith(color: AppColors.primary)),
                            if (medicines.isEmpty)
                              Text(AppLocalizations.of(context)!.noMedicinesAddedYet,
                                  style: AppTextStyles.bodySecondary),
                            for (var i = 0; i < medicines.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${i + 1}. ${medicines[i].name}',
                                        style: AppTextStyles.body.copyWith(
                                            fontWeight: FontWeight.bold)),
                                    Text(
                                      '${medicines[i].frequency} · '
                                      '${medicines[i].durationLabel} · '
                                      '${medicines[i].meal}',
                                      style: AppTextStyles.bodySecondary,
                                    ),
                                    if (medicines[i].notes.trim().isNotEmpty)
                                      Text(
                                        AppLocalizations.of(context)!.note(medicines[i].notes),
                                        style: AppTextStyles.caption.copyWith(
                                            color: AppColors.textSecondary),
                                      ),
                                  ],
                                ),
                              ),
                            if (tests.isNotEmpty) ...[
                              const Divider(color: AppColors.divider),
                              Text(AppLocalizations.of(context)!.requiredTestsAndScans,
                                  style: AppTextStyles.h3),
                              for (final t in tests)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text('• ${t.label}'),
                                ),
                            ],
                            if (rx.advice.trim().isNotEmpty) ...[
                              const Divider(color: AppColors.divider),
                              Text(AppLocalizations.of(context)!.doctorSInstructions, style: AppTextStyles.h3),
                              const SizedBox(height: 4),
                              Text(rx.advice),
                            ],
                            const SizedBox(height: 24),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${rx.doctorName}\n${rx.doctorTitle}',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              rx.isSent ? AppLocalizations.of(context)!.saved : AppLocalizations.of(context)!.previewOnlyNotSavedYet,
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: AppLocalizations.of(context)!.okBackToEditing,
                  onPressed: () => setState(() => _showPreview = false),
                  height: 48,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _previewLine(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: RichText(
          text: TextSpan(
            style: AppTextStyles.bodySecondary
                .copyWith(color: AppColors.textPrimary),
            children: [
              TextSpan(
                text: '$label: ',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
              TextSpan(text: value),
            ],
          ),
        ),
      );

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: .035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      );
}

// ───────────────────────── Small widgets (UI only) ─────────────────────────

class _PrescriptionBackground extends StatelessWidget {
  const _PrescriptionBackground();

  @override
  Widget build(BuildContext context) => const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, AppColors.background, AppColors.blobC],
            ),
          ),
          child: SizedBox.expand(),
        ),
      );
}

class _InlineEmptyState extends StatelessWidget {
  const _InlineEmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Column(
          children: [
            Icon(icon, size: 34, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(title, style: AppTextStyles.h3),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySecondary
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );}