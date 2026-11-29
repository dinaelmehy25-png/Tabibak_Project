import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validator_extension.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../cubit/edit_doctor_profile_logic/edit_doctor_profile_cubit.dart';
import '../models/edit_doctor_profile/doctor_profile_model.dart';
import 'doctor_navigation.dart';
import '../../auth/cubits/auth_cubit.dart';
import '../../auth/views/login_screen.dart';

enum _PhotoAction { gallery, camera, remove }

/// شاشة تعديل البيانات الشخصية والمهنية للطبيب.
/// فتحها: `Get.to(() => const EditDoctorProfileScreen())`
class EditDoctorProfileScreen extends StatelessWidget {
  const EditDoctorProfileScreen({super.key, this.doctorId = 'me'});

  final String doctorId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditDoctorProfileCubit()..load(doctorId),
      child: const _EditProfileView(),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView();

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  final _formKey = GlobalKey<FormState>();

  EditDoctorProfileCubit get _cubit => context.read<EditDoctorProfileCubit>();

  // ── Actions ─────────────────────────────────────────────────────────────
  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      _cubit.notify('يرجى تصحيح الحقول المظللة');
      return;
    }
    _cubit.save();
  }

  Future<void> _pick({
    required String title,
    required List<String> options,
    required String selected,
    required ValueChanged<String> onSelected,
  }) async {
    final value = await showAppBottomSheet<String>(
      context,
      title: title,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: options
            .map(
              (option) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(option, style: AppTextStyles.body),
                trailing: option == selected
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.pop(context, option),
              ),
            )
            .toList(),
      ),
      actions: [
        CustomButton(
          label: 'إغلاق',
          variant: ButtonVariant.outline,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
    if (!mounted || value == null) return;
    onSelected(value);
  }

  /// Bottom sheet: gallery / camera (phones only) / remove.
  Future<void> _changePhoto(bool hasPhoto) async {
    final canCamera = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    Widget option(IconData icon, String text, _PhotoAction action,
        {Color color = AppColors.primary}) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: color),
        title: Text(text, style: AppTextStyles.body.copyWith(color: color)),
        onTap: () => Navigator.pop(context, action),
      );
    }

    final action = await showAppBottomSheet<_PhotoAction>(
      context,
      title: 'الصورة الشخصية',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          option(Icons.photo_library_outlined, 'اختيار من المعرض',
              _PhotoAction.gallery),
          if (canCamera)
            option(Icons.photo_camera_outlined, 'التقاط صورة بالكاميرا',
                _PhotoAction.camera),
          if (hasPhoto)
            option(Icons.delete_outline, 'حذف الصورة', _PhotoAction.remove,
                color: AppColors.error),
        ],
      ),
      actions: [
        CustomButton(
          label: 'إغلاق',
          variant: ButtonVariant.outline,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _PhotoAction.gallery:
        await _cubit.pickPhoto(ImageSource.gallery);
      case _PhotoAction.camera:
        await _cubit.pickPhoto(ImageSource.camera);
      case _PhotoAction.remove:
        _cubit.removePhoto();
    }
  }

  static String _size(int bytes) => bytes < 1024 * 1024
      ? '${(bytes / 1024).round()} KB'
      : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  Future<void> _addTag() async {
    final tag = await showDialog<String>(
      context: context,
      builder: (_) => const _AddTagDialog(),
    );
    if (tag != null) _cubit.addTag(tag);
  }

  // ── Build ───────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocListener<EditDoctorProfileCubit, EditDoctorProfileState>(
      listenWhen: (p, c) => p.messageId != c.messageId && c.message != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(state.message!, style: AppTextStyles.bodySecondary),
              backgroundColor: AppColors.textPrimary,
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.background,
          bottomNavigationBar: const DoctorBottomNav(currentIndex: 2),
          body: AppBackground(
            child: SafeArea(
              child: BlocBuilder<EditDoctorProfileCubit, EditDoctorProfileState>(
                builder: (context, state) => switch (state.status) {
                  ProfileStatus.initial || ProfileStatus.loading =>
                    const Center(child: CircularProgressIndicator()),
                  ProfileStatus.failure => const Center(
                      child: Text('تعذّر تحميل البيانات',
                          style: AppTextStyles.body),
                    ),
                  ProfileStatus.ready => _content(state),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(EditDoctorProfileState state) {
    final p = state.draft!;
    return Column(
      children: [
        _topBar(state),
        Expanded(
          child: Form(
            key: _formKey,
            // New key on cancel => fields are rebuilt with the draft values.
            child: KeyedSubtree(
              key: ValueKey(state.formVersion),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  const SizedBox(height: 8),
                  _avatar(p, state.photo),
                  _section('البيانات الأساسية', [
                    _field(
                      label: 'الاسم بالكامل',
                      initialValue: p.name,
                      validator: (v) => v.validateFullName,
                      onChanged: (v) => _cubit.edit((x) => x.copyWith(name: v)),
                    ),
                    _field(
                      label: 'رقم الهاتف',
                      initialValue: p.phone,
                      keyboardType: TextInputType.phone,
                      direction: TextDirection.ltr,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (v) => v.validateEgyptianPhone,
                      onChanged: (v) =>
                          _cubit.edit((x) => x.copyWith(phone: v)),
                      suffix: const Padding(
                        padding: EdgeInsetsDirectional.only(start: 8, end: 12),
                        child: Center(widthFactor: 1, child: Text('🇪🇬 +20')),
                      ),
                    ),
                    _field(
                      label: 'البريد الإلكتروني',
                      initialValue: p.email,
                      keyboardType: TextInputType.emailAddress,
                      direction: TextDirection.ltr,
                      validator: (v) => v.validateEmail,
                      onChanged: (v) =>
                          _cubit.edit((x) => x.copyWith(email: v)),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _selectField(
                            label: 'النوع',
                            value: p.gender,
                            onTap: () => _pick(
                              title: 'النوع',
                              options: DoctorProfileOptions.genders,
                              selected: p.gender,
                              onSelected: (v) =>
                                  _cubit.edit((x) => x.copyWith(gender: v)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _field(
                            label: 'الرقم القومي',
                            initialValue: p.nationalId,
                            keyboardType: TextInputType.number,
                            direction: TextDirection.ltr,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(14),
                            ],
                            validator: (v) => v.validateNationalId,
                            onChanged: (v) =>
                                _cubit.edit((x) => x.copyWith(nationalId: v)),
                          ),
                        ),
                      ],
                    ),
                  ]),
                  _section('المؤهلات والدرجة العلمية', [
                    _selectField(
                      label: 'التخصص الرئيسي',
                      value: p.specialty,
                      onTap: () => _pick(
                        title: 'التخصص الرئيسي',
                        options: DoctorProfileOptions.specialties,
                        selected: p.specialty,
                        onSelected: (v) =>
                            _cubit.edit((x) => x.copyWith(specialty: v)),
                      ),
                    ),
                    _tags(p),
                    _selectField(
                      label: 'الدرجة العلمية',
                      value: p.degree,
                      onTap: () => _pick(
                        title: 'الدرجة العلمية',
                        options: DoctorProfileOptions.degrees,
                        selected: p.degree,
                        onSelected: (v) =>
                            _cubit.edit((x) => x.copyWith(degree: v)),
                      ),
                    ),
                    _field(
                      label: 'رقم ترخيص مزاولة المهنة',
                      initialValue: p.licenseNumber,
                      enabled: false,
                      direction: TextDirection.ltr,
                      suffix: const Icon(Icons.verified_outlined,
                          color: AppColors.primary),
                    ),
                    _field(
                      label: 'نبذة عن الطبيب',
                      initialValue: p.bio,
                      hint:
                          'اكتب نبذة عن خبراتك ومسيرتك المهنية وأبرز إنجازاتك...',
                      maxLines: 4,
                      maxLength: 400,
                      onChanged: (v) => _cubit.edit((x) => x.copyWith(bio: v)),
                    ),
                  ]),
                  _section('تسعير الخدمات والعنوان', [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _field(
                            label: 'سعر الكشف',
                            initialValue: '${p.consultationFee}',
                            keyboardType: TextInputType.number,
                            formatters: [FilteringTextInputFormatter.digitsOnly],
                            suffix: _currencySuffix(),
                            validator: (v) => v.validatePrice,
                            onChanged: (v) => _cubit.edit((x) =>
                                x.copyWith(consultationFee: int.tryParse(v) ?? 0)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _field(
                            label: 'سعر الاستشارة / الإعادة',
                            initialValue: '${p.followUpFee}',
                            keyboardType: TextInputType.number,
                            formatters: [FilteringTextInputFormatter.digitsOnly],
                            suffix: _currencySuffix(),
                            validator: _nonNegative,
                            onChanged: (v) => _cubit.edit((x) =>
                                x.copyWith(followUpFee: int.tryParse(v) ?? 0)),
                          ),
                        ),
                      ],
                    ),
                    _field(
                      label: 'عنوان العيادة',
                      initialValue: p.clinicAddress,
                      maxLines: 2,
                      onChanged: (v) =>
                          _cubit.edit((x) => x.copyWith(clinicAddress: v)),
                    ),
                  ]),
                  _DocumentsSection(
                    certificateNote: p.certificateNote,
                    fileLabel: p.certificateFileName == null
                        ? null
                        : '${p.certificateFileName} · ${_size(p.certificateFileSize ?? 0)}',
                    onUpdateCertificate: _cubit.pickCertificate,
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: _LanguageSwitchTile(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: CustomButton(
                      label: 'تسجيل الخروج',
                      icon: Icons.logout,
                      variant: ButtonVariant.danger,
                      height: 48,
                      onPressed: _logout,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _bottomActions(state),
      ],
    );
  }

  Future<void> _logout() async {
    final ok = await context.read<AuthCubit>().logout();
    if (!mounted) return;
    if (ok) Get.offAll(() => const LoginScreen());
  }

  /// Follow-up price may be 0 (free), the visit price may not.
  String? _nonNegative(String? v) {
    final n = int.tryParse((v ?? '').trim());
    return (n == null || n < 0) ? 'أدخل سعر الإعادة' : null;
  }

  // ── Pieces ──────────────────────────────────────────────────────────────
  Widget _topBar(EditDoctorProfileState state) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            const RoundBackButton(),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'تعديل البيانات الشخصية والمهنية',
                style: AppTextStyles.h3.copyWith(color: AppColors.primary),
              ),
            ),
            TextButton(
              onPressed: state.saving ? null : _save,
              child: Text(
                state.saving ? 'جارٍ الحفظ...' : 'حفظ 💾',
                style: AppTextStyles.body.copyWith(
                  color: state.changed
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _avatar(DoctorProfileModel p, Uint8List? photo) => Column(
        children: [
          AppAvatar(
            size: 112,
            initials: p.initials,
            image: photo == null ? null : MemoryImage(photo),
            verified: p.syndicateVerified,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _changePhoto(photo != null),
            icon: const Icon(Icons.photo_camera_outlined,
                color: AppColors.primary),
            label: Text(
              'تغيير الصورة الشخصية',
              style: AppTextStyles.body.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            'يفضل صورة رسمية بالزي الطبي بحجم أقصى 5 ميجابايت',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
      );

  Widget _tags(DoctorProfileModel p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'التخصصات الفرعية',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final tag in p.subSpecialties)
                InputChip(
                  label: Text(tag, style: AppTextStyles.caption),
                  backgroundColor: AppColors.primarySoft,
                  side: const BorderSide(color: AppColors.primarySoft),
                  deleteIconColor: AppColors.primary,
                  onDeleted: () => _cubit.removeTag(tag),
                ),
              ActionChip(
                avatar:
                    const Icon(Icons.add, size: 18, color: AppColors.primary),
                label: Text(
                  'إضافة',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: Theme.of(context).cardColor,
                side: const BorderSide(color: AppColors.primary),
                onPressed: _addTag,
              ),
            ],
          ),
        ],
      );

  Widget _currencySuffix() => Padding(
        padding: const EdgeInsetsDirectional.only(start: 8, end: 12),
        child: Center(
          widthFactor: 1,
          child: Text(
            'ج.م',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );

  Widget _bottomActions(EditDoctorProfileState state) => Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: const Border(top: BorderSide(color: AppColors.divider)),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: .07),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomButton(
                label: 'إلغاء التغييرات',
                icon: Icons.close,
                variant: ButtonVariant.outline,
                onPressed: state.changed ? _cubit.cancel : null,
                height: 44,
              ),
              const SizedBox(height: 8),
              CustomButton(
                label:
                    state.saving ? 'جارٍ الحفظ...' : 'حفظ التعديلات وإعادة النشر',
                icon: Icons.save_outlined,
                onPressed: state.saving ? null : _save,
                isLoading: state.saving,
                height: 48,
              ),
            ],
          ),
        ),
      );

  // ── Form helpers (UI only) ──────────────────────────────────────────────
  Widget _field({
    required String label,
    required String initialValue,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool enabled = true,
    int maxLines = 1,
    int? maxLength,
    TextDirection? direction,
    String? hint,
    Widget? suffix,
    List<TextInputFormatter>? formatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          initialValue: initialValue,
          onChanged: onChanged,
          keyboardType: keyboardType,
          validator: validator,
          enabled: enabled,
          maxLines: maxLines,
          maxLength: maxLength,
          textDirection: direction,
          inputFormatters: formatters,
          style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodySecondary
                .copyWith(color: AppColors.textDisabled),
            suffixIcon: suffix,
            filled: true,
            fillColor: Theme.of(context).cardColor,
            counterText: maxLength == null ? null : '',
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            border: _inputBorder(),
            enabledBorder: _inputBorder(),
            disabledBorder: _inputBorder(),
            focusedBorder: _inputBorder(color: AppColors.primary, width: 1.5),
            errorBorder: _inputBorder(color: AppColors.error),
            focusedErrorBorder: _inputBorder(color: AppColors.error, width: 1.5),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _inputBorder({Color? color, double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        borderSide:
            BorderSide(color: color ?? AppColors.fieldBorder, width: width),
      );

  Widget _selectField({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: Container(
              constraints: const BoxConstraints(minHeight: 50),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border.all(color: AppColors.fieldBorder),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(value, style: AppTextStyles.body)),
                  const Icon(Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        ],
      );

  Widget _section(String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 8),
                Text(title, style: AppTextStyles.h3),
              ],
            ),
            const SizedBox(height: 10),
            SectionCard(
              padding: const EdgeInsets.all(14),
              borderColor: AppColors.divider,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    children[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

// ───────────────────────── Dialog + documents (UI only) ─────────────────────

/// Dialog that asks for a new sub-specialty. Pops with the text (or null).
class _AddTagDialog extends StatefulWidget {
  const _AddTagDialog();

  @override
  State<_AddTagDialog> createState() => _AddTagDialogState();
}

class _AddTagDialogState extends State<_AddTagDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text('إضافة تخصص فرعي', style: AppTextStyles.h3),
        content: CustomTextField(
          label: 'اسم التخصص',
          controller: _controller,
          hint: 'اكتب اسم التخصص',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _controller.text.trim()),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

class _DocumentsSection extends StatefulWidget {
  const _DocumentsSection({
    required this.certificateNote,
    required this.fileLabel,
    required this.onUpdateCertificate,
  });

  final String certificateNote;

  /// "file.pdf · 240 KB" after the doctor picked a file (null before).
  final String? fileLabel;
  final VoidCallback onUpdateCertificate;

  @override
  State<_DocumentsSection> createState() => _DocumentsSectionState();
}

class _DocumentsSectionState extends State<_DocumentsSection> {
  bool _expanded = true; // UI-only

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      child: SectionCard(
        padding: const EdgeInsets.all(14),
        borderColor: AppColors.divider,
        child: Column(
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_outlined,
                      color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'وثائق التحقق المهني',
                      style: AppTextStyles.body
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            if (_expanded) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: const Row(
                  children: [
                    Expanded(child: Text('تم التحقق من الكارنيه النقابي')),
                    StatusBadge('تم التحقق', tone: BadgeTone.primary),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('شهادة التخصص', style: AppTextStyles.body),
                    const SizedBox(height: 4),
                    Text(
                      widget.certificateNote,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    if (widget.fileLabel != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.attach_file,
                              size: 16, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              widget.fileLabel!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              CustomButton(
                label: 'تحديث شهادة التخصص',
                icon: Icons.upload_file_outlined,
                color: AppColors.accent,
                onPressed: widget.onUpdateCertificate,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageSwitchTile extends StatelessWidget {
  const _LanguageSwitchTile();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EditDoctorProfileCubit, EditDoctorProfileState>(
      buildWhen: (a, b) => a.isArabic != b.isArabic,
      builder: (context, state) {
        return SectionCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          borderColor: AppColors.divider,
          child: Row(
            children: [
              const Icon(Icons.language, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'اللغة',
                  style:
                      AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                state.isArabic ? 'العربية' : 'English',
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(width: 4),
              Switch.adaptive(
                value: state.isArabic,
                activeColor: AppColors.primary,
                onChanged: (v) =>
                    context.read<EditDoctorProfileCubit>().setLanguage(v),
              ),
            ],
          ),
        );
      },
    );
  }
}