import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/section_card.dart';
import '../cubit/manage_schedule_logic/manage_schedule_cubit.dart';
import 'doctor_navigation.dart';
import '../models/manage_schedule/schedule_model.dart';

/// إعدادات جدول عمل الطبيب.
/// فتحها: `Get.to(() => const ManageScheduleScreen())`
class ManageScheduleScreen extends StatelessWidget {
  const ManageScheduleScreen({super.key, this.doctorId = 'me'});

  final String doctorId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ManageScheduleCubit()..load(doctorId),
      child: const _ScheduleView(),
    );
  }
}

class _ScheduleView extends StatefulWidget {
  const _ScheduleView();

  @override
  State<_ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<_ScheduleView> {
  /// 06:00 -> 23:30 every 30 minutes (minutes from midnight).
  static final List<int> _times = List<int>.generate(36, (i) => 360 + i * 30);

  // "Add vacation" form (UI only, not saved until the doctor taps add).
  final _vacationTitle = TextEditingController();
  DateTime? _vacationDate;

  ManageScheduleCubit get _cubit => context.read<ManageScheduleCubit>();

  @override
  void dispose() {
    _vacationTitle.dispose();
    super.dispose();
  }

  // ── Formatting ──────────────────────────────────────────────────────────
  String _time(int minutes) {
    final hour24 = minutes ~/ 60;
    final hour = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final min = (minutes % 60).toString().padLeft(2, '0');
    return '${hour.toString().padLeft(2, '0')}:$min '
        '${hour24 >= 12 ? 'مساءً' : 'صباحًا'}';
  }

  String _date(DateTime date) {
    const weekdays = [
      'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
    ];
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    return '${weekdays[date.weekday - 1]} ${date.day} ${months[date.month - 1]}';
  }

  // ── Vacation form ───────────────────────────────────────────────────────
  Future<DateTime?> _pickVacationDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = _vacationDate;
    final initial =
        current != null && !current.isBefore(today) ? current : today;
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(now.year + 5),
      helpText: 'اختاري تاريخ الإجازة',
      cancelText: 'إلغاء',
      confirmText: 'اختيار',
    );
  }

  Future<void> _selectVacationDate() async {
    final picked = await _pickVacationDate();
    if (picked != null && mounted) setState(() => _vacationDate = picked);
  }

  Future<void> _addVacation() async {
    final picked = _vacationDate ?? await _pickVacationDate();
    if (picked == null || !mounted) return;
    final added = _cubit.addVacation(_vacationTitle.text, picked);
    if (added) {
      _vacationTitle.clear();
      setState(() => _vacationDate = null);
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocListener<ManageScheduleCubit, ManageScheduleState>(
      listenWhen: (p, c) => p.messageId != c.messageId && c.message != null,
      listener: (context, state) => _showMessage(
        context,
        state.message!,
        success: state.messageSuccess,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.background,
          bottomNavigationBar: const DoctorBottomNav(currentIndex: 1),
          body: AppBackground(
            child: BlocBuilder<ManageScheduleCubit, ManageScheduleState>(
              builder: (context, state) => switch (state.status) {
                ScheduleStatus.initial || ScheduleStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                ScheduleStatus.failure => const Center(
                    child:
                        Text('تعذّر تحميل الجدول', style: AppTextStyles.body),
                  ),
                ScheduleStatus.ready => _content(state),
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String text, {required bool success}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                success ? Icons.check_box_rounded : Icons.info_rounded,
                color: success ? Colors.greenAccent : Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  text,
                  style: AppTextStyles.body.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textSecondary,
          elevation: 8,
          duration: const Duration(seconds: 3),
          // Above the bottom bar.
          margin: const EdgeInsets.fromLTRB(40, 0, 40, 150),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      );
  }

  Widget _content(ManageScheduleState state) {
    final s = state.draft!;
    return Stack(
      children: [
        SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _header(state)),
              SliverToBoxAdapter(child: _generalSettings(s)),
              SliverToBoxAdapter(child: _weeklySchedule(s)),
              SliverToBoxAdapter(child: _vacationsSection(s)),
              const SliverToBoxAdapter(child: SizedBox(height: 190)),
            ],
          ),
        ),
        Align(alignment: Alignment.bottomCenter, child: _bottomBar(state)),
      ],
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────
  Widget _header(ManageScheduleState state) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(
          children: [
            const RoundBackButton(),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'إعدادات جدول المواعيد والعمل',
                style: AppTextStyles.h2.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              onPressed: state.saving ? null : _cubit.save,
              tooltip: 'حفظ',
              icon: const Icon(Icons.check_rounded, color: AppColors.primary),
            ),
            if (state.dirty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text('غير محفوظ',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.primary)),
              ),
          ],
        ),
      );

  // ── General settings ────────────────────────────────────────────────────
  Widget _generalSettings(ScheduleModel s) {
    final String hint;
    if (s.maxInvalid) {
      hint = 'أدخلي رقمًا من 1 إلى 60.';
    } else if (s.maxPatients > s.maxCapacity && s.maxCapacity > 0) {
      hint = 'الحد الأقصى أكبر من سعة أطول يوم (${s.maxCapacity} موعد).';
    } else {
      hint = 'يتوقف الحجز تلقائيًا عند الوصول لهذا العدد.';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('إعدادات الجلسة العامة',
                style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 14),
            _fieldLabel('مدة الكشف'),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final minutes in ScheduleModel.durations)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                          start: minutes == ScheduleModel.durations.first ? 0 : 8),
                      child: _durationChip(minutes, s.duration == minutes),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            _fieldLabel('أقصى عدد كشوفات (مريض/يوم)'),
            const SizedBox(height: 8),
            Row(
              children: [
                _NumberButton(
                  icon: Icons.remove,
                  onTap: s.maxPatients > ScheduleModel.minPatients
                      ? () => _cubit.setMaxPatients(s.maxPatients - 1)
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      border: Border.all(
                          color: s.maxInvalid
                              ? AppColors.error
                              : AppColors.fieldBorder),
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: Text('${s.maxPatients}',
                        style: AppTextStyles.h3
                            .copyWith(color: AppColors.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                _NumberButton(
                  icon: Icons.add,
                  onTap: s.maxPatients < ScheduleModel.maxPatientsLimit
                      ? () => _cubit.setMaxPatients(s.maxPatients + 1)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              hint,
              style: AppTextStyles.caption.copyWith(
                  color: s.maxInvalid
                      ? AppColors.error
                      : AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            _emergencyCard(s),
          ],
        ),
      ),
    );
  }

  Widget _durationChip(int minutes, bool selected) => InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _cubit.setDuration(minutes),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.fieldBorder,
              width: 1.4,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$minutes دقيقة',
            style: AppTextStyles.body.copyWith(
              color: selected ? Colors.white : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );

  Widget _emergencyCard(ScheduleModel s) {
    final closed = s.emergencyClosed;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: closed ? AppColors.error.withValues(alpha: .08) : AppColors.background,
        border: Border.all(color: closed ? AppColors.error : AppColors.fieldBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إغلاق حجز اليوم فورًا',
                  style: AppTextStyles.body.copyWith(
                    color: closed ? AppColors.error : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  closed
                      ? 'الحجز مغلق الآن. أوقفي المفتاح لإعادة فتحه.'
                      : 'يوقف الحجوزات الأونلاين الجديدة مؤقتًا.',
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Switch(
            value: closed,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.error,
            onChanged: _cubit.setEmergencyClosed,
          ),
        ],
      ),
    );
  }

  // ── Weekly schedule ─────────────────────────────────────────────────────
  Widget _weeklySchedule(ScheduleModel s) {
    final hours = s.weeklyHours;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text('تحديد أيام وساعات العيادة',
                    style: AppTextStyles.h3
                        .copyWith(color: AppColors.textPrimary)),
              ),
              const SizedBox(width: 8),
              Text(
                '${s.activeDays} أيام · '
                '${hours.toStringAsFixed(hours % 1 == 0 ? 0 : 1)} ساعة أسبوعيًا',
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final day in s.days) _dayCard(day, s),
        ],
      ),
    );
  }

  Widget _dayCard(WorkDayModel day, ScheduleModel s) {
    final invalid = day.invalid;
    final canApply = s.days.any((o) =>
        o.key != day.key && o.open && (o.start != day.start || o.end != day.end));

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SectionCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(day.name,
                          style: AppTextStyles.h3
                              .copyWith(color: AppColors.textPrimary)),
                      const SizedBox(height: 3),
                      Text(
                        day.open
                            ? 'مفتوح للحجز'
                            : (day.key == 'fri'
                                ? 'عطلة أسبوعية (مغلق)'
                                : 'يوم إجازة (مغلق)'),
                        style: AppTextStyles.caption.copyWith(
                          color: day.open
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: day.open,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                  onChanged: (value) => _cubit.toggleDay(day.key, value),
                ),
              ],
            ),
            if (day.open) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _TimeField(
                      label: 'بداية العمل',
                      value: day.start,
                      times: _times,
                      format: _time,
                      invalid: invalid,
                      onChanged: (v) => _cubit.setStart(day.key, v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TimeField(
                      label: 'نهاية العمل',
                      value: day.end,
                      times: _times,
                      format: _time,
                      invalid: invalid,
                      onChanged: (v) => _cubit.setEnd(day.key, v),
                    ),
                  ),
                ],
              ),
              if (invalid)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'وقت النهاية لازم يكون بعد وقت البداية.',
                      style: AppTextStyles.caption.copyWith(
                          color: AppColors.error, fontWeight: FontWeight.w600),
                    ),
                  ),
                )
              else ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          'يتسع لـ ${day.capacity(s.duration)} موعد كشف',
                          style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    if (canApply)
                      TextButton(
                        onPressed: () => _cubit.applyToOpen(day.key),
                        child: Text(
                          'تطبيق على كل الأيام المفتوحة',
                          style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  // ── Vacations ───────────────────────────────────────────────────────────
  Widget _vacationsSection(ScheduleModel s) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الإجازات القادمة والاستثناءات',
                style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            if (s.vacations.isEmpty)
              SectionCard(
                child: Center(
                  child: Text('لا توجد إجازات قادمة.',
                      style: AppTextStyles.bodySecondary
                          .copyWith(color: AppColors.textSecondary)),
                ),
              )
            else
              for (final vacation in s.vacations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SectionCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(Icons.event_busy_rounded,
                              color: AppColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${vacation.title} - ${_date(vacation.date)}',
                            style: AppTextStyles.body.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _cubit.removeVacation(vacation.id),
                          child: Text(
                            'إلغاء',
                            style: AppTextStyles.bodySecondary.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            const SizedBox(height: 4),
            _addVacationCard(),
          ],
        ),
      );

  Widget _addVacationCard() => SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('إضافة إجازة جديدة',
                style: AppTextStyles.body.copyWith(
                    color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            CustomTextField(
              controller: _vacationTitle,
              label: 'سبب الإجازة (اختياري)',
              hint: 'مثال: إجازة شخصية',
              prefixIcon: Icons.edit_calendar_rounded,
            ),
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              onTap: _selectVacationDate,
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  border: Border.all(color: AppColors.fieldBorder),
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded,
                        color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _vacationDate == null
                            ? 'تاريخ الإجازة'
                            : _date(_vacationDate!),
                        style: AppTextStyles.body.copyWith(
                          color: _vacationDate == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            CustomButton(
              label: 'إضافة الإجازة',
              icon: Icons.add_rounded,
              onPressed: _addVacation,
            ),
          ],
        ),
      );

  // ── Bottom bar ──────────────────────────────────────────────────────────
  Widget _bottomBar(ManageScheduleState state) {
    final errors = state.draft!.errors;
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: .10),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomButton(
            label: 'إعادة الضبط للافتراضي',
            icon: Icons.restart_alt_rounded,
            variant: ButtonVariant.outline,
            onPressed: _cubit.reset,
          ),
          const SizedBox(height: 9),
          CustomButton(
            label: state.saving
                ? 'جارٍ الحفظ…'
                : errors > 0
                    ? 'راجعي $errors حقل قبل الحفظ'
                    : 'حفظ وتحديث جدول العمل',
            icon: Icons.save_rounded,
            isLoading: state.saving,
            onPressed: state.saving ? null : _cubit.save,
            color: errors > 0 ? AppColors.error : AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) => Text(
        text,
        style: AppTextStyles.bodySecondary.copyWith(
            color: AppColors.textSecondary, fontWeight: FontWeight.w600),
      );
}

// ───────────────────────── Small widgets (UI only) ─────────────────────────

class _NumberButton extends StatelessWidget {
  const _NumberButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 44,
        height: 44,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            disabledForegroundColor: AppColors.textDisabled,
            side: BorderSide(
                color: onTap == null ? AppColors.divider : AppColors.primary),
            padding: EdgeInsets.zero,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Icon(icon, size: 19),
        ),
      );
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.times,
    required this.format,
    required this.onChanged,
    required this.invalid,
  });

  final String label;
  final int value;
  final List<int> times;
  final String Function(int) format;
  final ValueChanged<int> onChanged;
  final bool invalid;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final borderColor = invalid ? AppColors.error : AppColors.fieldBorder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🕒 $label',
          style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<int>(
          value: times.contains(value) ? value : times.first,
          isExpanded: true,
          menuMaxHeight: 320,
          style: AppTextStyles.bodySecondary.copyWith(
              color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 9, vertical: 11),
            border: _border(borderColor),
            enabledBorder: _border(borderColor),
            focusedBorder: _border(AppColors.primary, 1.5),
          ),
          items: [
            for (final time in times)
              DropdownMenuItem(
                value: time,
                child: Text(format(time), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
