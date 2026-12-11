import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabibak/features/doctor/cubit/consultation_logic/consultation_cubit.dart';
import 'package:tabibak/features/doctor/models/consultation/consultation_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/services/profile_photo_helper.dart';
import '../../../../core/storage/hive_service.dart';
import 'doctor_view_records_screen.dart';
import 'e_prescription_screen.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';


/// شاشة جلسة الكشف الطبي الحالية
/// المنطق (التايمر، الإنهاء، تكرار الروشتة) في [ConsultationCubit]،
/// والبيانات تجريبية لحد ما الـ API يتوصل
class MedicalSessionScreen extends StatelessWidget {
  const MedicalSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConsultationCubit()..load(),
      child: const _MedicalSessionView(),
    );
  }
}

class _MedicalSessionView extends StatelessWidget {
  const _MedicalSessionView();

  static const double _maxContentWidth = 430;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: BlocConsumer<ConsultationCubit, ConsultationState>(
                listenWhen: (p, c) =>
                    c.message != null && p.messageId != c.messageId,
                listener: (context, state) =>
                    AppToast.show(context, state.message!),
                builder: (context, state) {
                  switch (state.status) {
                    case ConsultationStatus.loading:
                      return const Center(child: CircularProgressIndicator());
                    case ConsultationStatus.failure:
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.errorMessage ?? AppLocalizations.of(context)!.anErrorOccurred,
                                style: AppTextStyles.bodySecondary,
                              ),
                              const SizedBox(height: 16),
                              CustomButton(
                                label: AppLocalizations.of(context)!.retry,
                                onPressed: () =>
                                    context.read<ConsultationCubit>().load(),
                              ),
                            ],
                          ),
                        ),
                      );
                    case ConsultationStatus.empty:
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(AppLocalizations.of(context)!.noPatientIsInThe,
                                  style: AppTextStyles.h2),
                              const SizedBox(height: 8),
                              Text(
                                AppLocalizations.of(context)!.thePatientWillAppearHere,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodySecondary,
                              ),
                              const SizedBox(height: 16),
                              CustomButton(
                                label: AppLocalizations.of(context)!.refresh,
                                onPressed: () =>
                                    context.read<ConsultationCubit>().load(),
                              ),
                            ],
                          ),
                        ),
                      );
                    case ConsultationStatus.finished:
                      return _buildFinishedView(context, state);
                    case ConsultationStatus.active:
                      return _buildSessionView(context, state);
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSessionView(BuildContext context, ConsultationState state) {
    final cubit = context.read<ConsultationCubit>();
    final patient = state.consultation!.patient;
    final previous = patient.previousPrescription;

    return Column(
      children: [
        _buildHeader(context),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 12),
            children: [
              _buildDurationBadge(context, state),
              const SizedBox(height: 14),
              _buildPatientCard(context, patient),
              const SizedBox(height: 12),
              _buildPrescriptionActions(context, patient),
              if (previous != null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                  child: Text(
                    AppLocalizations.of(context)!.lastPrescriptionIssuedToThe,
                    style: AppTextStyles.h3,
                  ),
                ),
                _buildPreviousPrescription(context, cubit, state, previous),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
        _buildBottomActions(context, state),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        children: [
          const RoundBackButton(),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.currentConsultationSession,
              style: AppTextStyles.h3.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationBadge(BuildContext context, ConsultationState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            AppLocalizations.of(context)!.sessionTimeMinutes(state.formattedTime),
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientCard(
    BuildContext context,
    ConsultationPatientModel patient,
  ) {
    final photo = _patientPhoto(patient.id);
    return _ScreenCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: photo == null
                      ? const LinearGradient(
                          colors: [AppColors.primary, AppColors.tealLight],
                        )
                      : null,
                  image: photo == null
                      ? null
                      : DecorationImage(
                          image: MemoryImage(photo),
                          fit: BoxFit.cover,
                        ),
                ),
                child: photo == null
                    ? Text(
                        patient.initials,
                        style: AppTextStyles.h2.copyWith(color: Colors.white),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        if (patient.age != null)
                          _PatientTag(label: AppLocalizations.of(context)!.yearsOld2(patient.age!)),
                        if (patient.gender != null &&
                            patient.gender!.isNotEmpty)
                          _PatientTag(label: LocaleCubit.dv(patient.gender!)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (patient.vitals.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                for (var i = 0; i < patient.vitals.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _VitalCard(
                      icon: patient.vitals[i].icon,
                      label: patient.vitals[i].label,
                      value: patient.vitals[i].value,
                      unit: patient.vitals[i].unit,
                    ),
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 12),
          CustomButton(
            label: AppLocalizations.of(context)!.openMedicalRecordAndScans,
            icon: Icons.folder_open_outlined,
            variant: ButtonVariant.outline,
            height: 44,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MedicalRecordsScreen(patientId: patient.id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// صورة المريض من نفس السجل الطبي اللي شاشة السجلات بتقرأ منه
  /// (Hive: medical_records، مفتاح patient:<id>). المريض اللي جاي من الطابور
  /// برقم مؤقت (q-…) أو من الديمو سجله محفوظ تحت 'me'، زي ما
  /// doctor_view_records_cubit بيعمل. مفيش صورة ← الحرف الأول زي الأول.
  Uint8List? _patientPhoto(String patientId) {
    try {
      final id =
          (patientId == 'demo' || patientId.startsWith('q-')) ? 'me' : patientId;
      final raw = HiveService.box(HiveService.medicalRecords).get('patient:$id');
      if (raw is Map && raw['photoBase64'] is String) {
        return ProfilePhotoHelper.decode(raw['photoBase64'] as String);
      }
    } catch (_) {}
    return null;
  }

  Widget _buildPrescriptionActions(
    BuildContext context,
    ConsultationPatientModel patient,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _PrescriptionActionCard(
            icon: Icons.edit_note_rounded,
            title: AppLocalizations.of(context)!.writeAnEPrescription,
            subtitle: AppLocalizations.of(context)!.addMedicinesDosesAndRequired,
            buttonLabel: AppLocalizations.of(context)!.createANewPrescription,
            buttonIcon: Icons.note_add_outlined,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    ElectronicPrescriptionScreen(
                      patientId: patient.id,
                      patientName: patient.name,
                      patientAge: patient.age,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviousPrescription(
    BuildContext context,
    ConsultationCubit cubit,
    ConsultationState state,
    PreviousPrescriptionModel previous,
  ) {
    return _ScreenCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            previous.headline,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < previous.medicines.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _MedicineTile(
              name: previous.medicines[i].name,
              directions: previous.medicines[i].directions,
            ),
          ],
          const SizedBox(height: 12),
          CustomButton(
            label: state.isPrescriptionRepeated
                ? AppLocalizations.of(context)!.addedToThePrescription
                : AppLocalizations.of(context)!.repeatThePreviousPrescription,
            icon: state.isPrescriptionRepeated
                ? Icons.check_circle_outline
                : Icons.repeat_rounded,
            variant: ButtonVariant.outline,
            height: 44,
            onPressed: state.isPrescriptionRepeated
                ? null
                : cubit.repeatPreviousPrescription,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, ConsultationState state) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomButton(
              label: AppLocalizations.of(context)!.endSessionAndCallThe,
              icon: Icons.check_circle_outline_rounded,
              height: 48,
              onPressed: () => _confirmFinishSession(context, state),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmFinishSession(
    BuildContext context,
    ConsultationState state,
  ) async {
    final cubit = context.read<ConsultationCubit>();
    final name = state.consultation!.patient.name;

    final shouldFinish = await showAppBottomSheet<bool>(
      context,
      title: AppLocalizations.of(context)!.endTheSessionOf(name),
      message: AppLocalizations.of(context)!.theNotesWillBeSaved,
      actions: [
        Row(
          children: [
            Expanded(
              child: CustomButton(
                label: AppLocalizations.of(context)!.back,
                variant: ButtonVariant.outline,
                height: 46,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomButton(
                label: AppLocalizations.of(context)!.confirmEnding,
                height: 46,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    );

    if (shouldFinish != true) return;
    cubit.finishSession();
  }

  Widget _buildFinishedView(BuildContext context, ConsultationState state) {
    final next = state.consultation?.nextPatient;
    final nextText = next == null
        ? ''
        : AppLocalizations.of(context)!.callingTheNextPatientNumber(next.name, next.queueNumber);

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 44),
          ),
          const SizedBox(height: 18),
          Text(AppLocalizations.of(context)!.sessionEnded, style: AppTextStyles.h2),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.sessionTimeMinutes2(state.formattedTime, nextText),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 22),
          if (next != null) ...[
            CustomButton(
              label: AppLocalizations.of(context)!.startTheNextPatientS,
              onPressed: () => context.read<ConsultationCubit>().load(),
            ),
            const SizedBox(height: 12),
          ],
          CustomButton(
            label: AppLocalizations.of(context)!.showTheSessionAgain,
            onPressed: () => context.read<ConsultationCubit>().reopenSession(),
          ),
        ],
      ),
    );
  }
}

/// كارت موحد للشاشة يعتمد على الـ SectionCard المشتركة.
class _ScreenCard extends StatelessWidget {
  const _ScreenCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SectionCard(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

class _PatientTag extends StatelessWidget {
  const _PatientTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.primary),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _VitalCard extends StatelessWidget {
  const _VitalCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  final String icon;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 5,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontSize: 10.5,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            unit,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontSize: 9.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrescriptionActionCard extends StatelessWidget {
  const _PrescriptionActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final IconData buttonIcon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.primary;

    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CustomButton(
            label: buttonLabel,
            icon: buttonIcon,
            height: 48,
            color: color,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

class _MedicineTile extends StatelessWidget {
  const _MedicineTile({
    required this.name,
    required this.directions,
  });

  final String name;
  final String directions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.medication_outlined,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  directions,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
