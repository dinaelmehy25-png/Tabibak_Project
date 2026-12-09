   import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_loading.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/section_card.dart';
import '../cubit/manual_cash_booking_logic/manual_cash_booking_cubit.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

/// تسجيل حجز يدوي (Walk-in): البيانات من ManualCashBookingCubit.
/// الشاشة UI بس: بتحتفظ بس بالحقول النصية والفورم لأنهم widgets.
class ManualCashBookingScreen extends StatefulWidget {
  const ManualCashBookingScreen({super.key});

  @override
  State<ManualCashBookingScreen> createState() => _ManualCashBookingScreenState();
}

class _ManualCashBookingScreenState extends State<ManualCashBookingScreen> {
  final _form = GlobalKey<FormState>();
  final _search = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _age = TextEditingController();
  final _fee = TextEditingController(); // سعر الزيارة اللي بيتسجل
  bool _feeTyped = false; // المساعدة كتبت في خانة السعر بنفسها؟
  bool _feeSeeded = false; // اتعبّت الخانة أول مرة؟

  @override
  void dispose() {
    for (final c in [_search, _name, _phone, _age, _fee]) {
      c.dispose();
    }
    super.dispose();
  }

  // ملء الحقول من مريض مسجل (النوع والبحث بيتظبطوا في الـ cubit)
  void _fill(ManualCashBookingCubit cubit, PatientRecord p) {
    _name.text = p.$1;
    _phone.text = p.$2;
    _age.text = p.$3;
    _search.clear();
    AppToast.show(context, cubit.fillFrom(p));
  }

  // تعبئة خانة السعر من مصدر النوع المختار (بروفايل الدكتور المنشور).
  // 0 = مفيش سعر معروف، فالخانة بتفضل فاضية والمساعدة تكتبه بنفسها.
  void _prefillFee(ManualCashBookingCubit cubit) {
    final v = cubit.suggestedFee;
    _fee.text = v > 0 ? '$v' : '';
    _feeTyped = false;
  }

  // تغيير نوع الحضور: بيعيد تعبئة السعر من نوعه الجديد، إلا لو المساعدة كتبت
  // في الخانة بنفسها — ساعتها رقمها هو اللي بيفضل زي ما هو.
  void _selectType(ManualCashBookingCubit cubit, int type) {
    cubit.selectType(type);
    if (!_feeTyped) _prefillFee(cubit);
  }

  // مسح الحقول والفورم (الأعلام بترجع لأولها من الـ cubit)
  void _clearForm() {
    _form.currentState?.reset();
    for (final c in [_search, _name, _phone, _age, _fee]) {
      c.clear();
    }
  }

  // تأكيد الحجز: لو البيانات سليمة بيظهر "تم الحجز"
  Future<void> _confirm(ManualCashBookingCubit cubit) async {
    if (_form.currentState!.validate()) {
      final error = await cubit.confirm(
          _name.text.trim(), int.parse(_fee.text.trim()));
      if (error != null && mounted) AppToast.show(context, error);
    } else {
      AppToast.show(context, AppLocalizations.of(context)!.pleaseCorrectTheHighlightedFields);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ManualCashBookingCubit()..load(),
      child: BlocBuilder<ManualCashBookingCubit, ManualCashBookingState>(
        builder: (context, state) => switch (state) {
          ManualCashBookingReady s =>
            s.done ? _confirmation(context, s) : _bookingForm(context, s),
          ManualCashBookingFailure(:final message) => Scaffold(
              backgroundColor: Colors.white,
              body: ErrorState(
                  message: message, onRetry: context.read<ManualCashBookingCubit>().load),
            ),
          _ => const Scaffold(backgroundColor: Colors.white, body: FullScreenLoading()),
        },
      ),
    );
  }

  Widget _bookingForm(BuildContext context, ManualCashBookingReady s) {
    final cubit = context.read<ManualCashBookingCubit>();

    // أول ما الفورم يظهر: خانة السعر بتتعبى من بروفايل الدكتور للنوع الافتراضي.
    // بعد أول frame، عشان مفيش كتابة في الـ controller أثناء البناء.
    if (!_feeSeeded) {
      _feeSeeded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _prefillFee(cubit);
      });
    }

    // عنوان قسم بشريط جانبي (بيتكرر مرتين)
    Widget sectionTitle(String text) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: Row(children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 8),
            Text(text, style: AppTextStyles.h3),
          ]),
        );

    final labelStyle = AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppTopBar(title: AppLocalizations.of(context)!.manualWalkInBooking),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            // ═══════════ 1) البحث عن مريض ═══════════
            CustomTextField(
              label: AppLocalizations.of(context)!.searchByPatientName,
              prefixIcon: Icons.search,
              controller: _search,
              onChanged: cubit.searchChanged,
            ),
            if (s.query.trim().length >= 2) ...[
              const SizedBox(height: 8),
              SectionCard(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  if (s.results.isEmpty)
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(AppLocalizations.of(context)!.noPatientRegisteredWithThis,
                          style: AppTextStyles.bodySecondary),
                    ),
                  for (final p in s.results)
                    InkWell(
                      onTap: () => _fill(cubit, p),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(children: [
                          Expanded(
                            child: Text(p.$1,
                                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                          ),
                          if (p.$2.isNotEmpty)
                            Text('+20 ${p.$2}',
                                textDirection: TextDirection.ltr, style: AppTextStyles.caption),
                        ]),
                      ),
                    ),
                ]),
              ),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: cubit.lastPatient == null
                    ? null
                    : () => _fill(cubit, cubit.lastPatient!),
                child: Text(AppLocalizations.of(context)!.recallAPatientSLast,
                    style: AppTextStyles.bodySecondary.copyWith(
                        color: AppColors.primary, fontWeight: FontWeight.w700)),
              ),
            ),

            // ═══════════ 2) بيانات المريض الأساسية ═══════════
            sectionTitle(AppLocalizations.of(context)!.basicPatientData),
            SectionCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CustomTextField(
                  label: AppLocalizations.of(context)!.name,
                  hint: AppLocalizations.of(context)!.patientSFullName,
                  controller: _name,
                  validator: (v) => (v ?? '').trim().split(RegExp(r'\s+')).length < 2
                      ? AppLocalizations.of(context)!.enterFullName
                      : null,
                ),
                const SizedBox(height: 16),

                // رقم الهاتف: كود الدولة + الرقم (من اليسار لليمين زي التصميم)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.radius),
                        border: Border.all(color: AppColors.fieldBorder, width: 1.2),
                      ),
                      child: Text('🇪🇬 +20',
                          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CustomTextField(
                        label: AppLocalizations.of(context)!.phoneNumber,
                        hint: '1xx xxxx xxx',
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        textDirection: TextDirection.ltr,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) => RegExp(r'^1\d{9}$').hasMatch(v ?? '')
                            ? null
                            : AppLocalizations.of(context)!.invalidPhone10,
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),

                // السن + النوع
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    // 24 = ارتفاع عنوان "النوع" عشان الصندوقين يتحاذوا
                    child: Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: CustomTextField(
                        label: AppLocalizations.of(context)!.age2,
                        hint: AppLocalizations.of(context)!.ageInYears,
                        controller: _age,
                        keyboardType: TextInputType.number,
                        maxLength: 3,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          return n == null || n > 120 ? AppLocalizations.of(context)!.enterValidAge : null;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(AppLocalizations.of(context)!.gender, style: labelStyle),
                      const SizedBox(height: 6),
                      Container(
                        height: 60,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(AppTheme.radius),
                        ),
                        child: Row(children: [
                          // (النص، ذكر؟)
                          for (final g in [(AppLocalizations.of(context)!.male, true), (AppLocalizations.of(context)!.female, false)])
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => cubit.selectGender(g.$2),
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: s.male == g.$2 ? AppColors.primary : null,
                                    borderRadius: BorderRadius.circular(AppTheme.radius - 4),
                                  ),
                                  child: Text(g.$1,
                                      style: AppTextStyles.caption.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: s.male == g.$2
                                              ? Colors.white
                                              : AppColors.textSecondary)),
                                ),
                              ),
                            ),
                        ]),
                      ),
                    ]),
                  ),
                ]),
                const SizedBox(height: 16),

                // نوع الحضور
                Text(AppLocalizations.of(context)!.visitType2, style: labelStyle),
                const SizedBox(height: 6),
                // (الاسم) — سعر النوع بيتعرض تحته من بروفايل الدكتور،
                // والتحاليل بدون سعر لأن المساعدة بيكتبه
                for (final (i, t) in [
                  AppLocalizations.of(context)!.newVisit,
                  AppLocalizations.of(context)!.followUpConsultation,
                  AppLocalizations.of(context)!.showTestsScans,
                ].indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SectionCard(
                      onTap: () => _selectType(cubit, i),
                      selected: s.type == i,
                      borderColor: s.type == i ? null : AppColors.fieldBorder,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t,
                                  style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: s.type == i
                                          ? AppColors.primary
                                          : AppColors.textPrimary)),
                              // سعر النوع من بروفايل الدكتور. تحاليل ملهاش سعر
                              // (المساعدة بيكتبه)، ولو مفيش بروفايل منشور أو
                              // الدكتور ماسجّلش سعره مفيش رقم خالص — مفيش بديل.
                              if (cubit.feeForType(i) > 0)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(AppLocalizations.of(context)!.egp(cubit.feeForType(i)),
                                      style: AppTextStyles.caption),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: s.type == i ? AppColors.primary : null,
                            border: s.type == i
                                ? null
                                : Border.all(color: AppColors.fieldBorder, width: 2),
                          ),
                          child: s.type == i
                              ? const Icon(Icons.check, size: 12, color: Colors.white)
                              : null,
                        ),
                      ]),
                    ),
                  ),
                const SizedBox(height: 8),

                // سعر الزيارة: بيتعبى تلقائيًا من بروفايل الدكتور حسب النوع،
                // والمساعدة تقدر تعدّله — واللي في الخانة هو اللي بيتسجل.
                CustomTextField(
                  label: AppLocalizations.of(context)!.visitPriceEgp,
                  hint: AppLocalizations.of(context)!.enterTheVisitPrice,
                  controller: _fee,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => _feeTyped = true,
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    return n == null || n <= 0 ? AppLocalizations.of(context)!.enterTheVisitPrice : null;
                  },
                ),
              ]),
            ),

            // ═══════════ 3) موقع المريض في طابور اليوم ═══════════
            sectionTitle(AppLocalizations.of(context)!.patientSPositionInToday),
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                  child: SectionCard(
                    selected: true,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(AppLocalizations.of(context)!.expectedTicketNumber,
                          textAlign: TextAlign.center, style: labelStyle),
                      const SizedBox(height: 4),
                      Text('#${s.ticket}',
                          style: AppTextStyles.h1.copyWith(color: AppColors.primary)),
                    ]),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SectionCard(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(AppLocalizations.of(context)!.expectedEntryTime,
                          textAlign: TextAlign.center, style: labelStyle),
                      const SizedBox(height: 4),
                      Text('~${LocaleCubit.dv(s.time)}', style: AppTextStyles.h2),
                    ]),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),

            // حالة طارئة: بتغيّر رقم التذكرة والوقت
            SectionCard(
              onTap: () => cubit.setUrgent(!s.urgent),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(children: [
                Checkbox(
                  value: s.urgent,
                  onChanged: (v) => cubit.setUrgent(v ?? false),
                  activeColor: AppColors.primary,
                ),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(AppLocalizations.of(context)!.emergencyEntryPriority,
                        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                    Text(AppLocalizations.of(context)!.thePatientMovesUpIn,
                        style: AppTextStyles.caption),
                  ]),
                ),
              ]),
            ),
          ],
        ),
      ),

      // ═══════════ 4) الأزرار الثابتة تحت ═══════════
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              CustomButton(
                label: AppLocalizations.of(context)!.cancelAndReset,
                variant: ButtonVariant.outline,
                height: 44,
                onPressed: () {
                  _clearForm();
                  cubit.reset();
                  _prefillFee(cubit);
                  AppToast.show(context, AppLocalizations.of(context)!.resetDone);
                },
              ),
              const SizedBox(height: 8),
              CustomButton(
                label: AppLocalizations.of(context)!.confirmBookingAndIssueTicket(s.ticket),
                height: 48,
                onPressed: () => _confirm(cubit),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  // ═══════════ 5) شاشة "تم الحجز وإصدار التذكرة" ═══════════
  Widget _confirmation(BuildContext context, ManualCashBookingReady s) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                    color: AppColors.secondary, shape: BoxShape.circle),
                child: const Icon(Icons.check, size: 32, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(AppLocalizations.of(context)!.bookedAndTicketIssued, style: AppTextStyles.h2),
              const SizedBox(height: 20),
              SectionCard(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(children: [
                    Text(AppLocalizations.of(context)!.ticketNumber, style: AppTextStyles.caption),
                    Text('#${s.ticket}',
                        style: AppTextStyles.h1.copyWith(color: AppColors.primary)),
                    const SizedBox(height: 12),
                    Text(_name.text.trim(), style: AppTextStyles.h2),
                    const SizedBox(height: 4),
                    Text(AppLocalizations.of(context)!.expectedEntry(LocaleCubit.dv(s.time), s.urgent ? AppLocalizations.of(context)!.prioritySuffix : ''),
                        style: AppTextStyles.caption),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                label: AppLocalizations.of(context)!.bookAnotherPatient,
                height: 48,
                onPressed: () {
                  final cubit = context.read<ManualCashBookingCubit>();
                  _clearForm();
                  cubit.reset();
                  _prefillFee(cubit);
                },
              ),
              const SizedBox(height: 8),
              CustomButton(
                label: AppLocalizations.of(context)!.back,
                variant: ButtonVariant.outline,
                height: 44,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ]),
          ),
        ),
      );
}
