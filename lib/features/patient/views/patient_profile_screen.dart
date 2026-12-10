import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/localization/locale_cubit.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/error_state.dart';
import '../../auth/views/login_screen.dart';
import '../models/patient_model.dart';
import '../cubit/patient_profile_logic/patient_profile_cubit.dart';
import '../cubit/patient_profile_logic/patient_profile_state.dart';
import 'patient_navigation.dart';
import '../../../l10n/app_localizations.dart';

/// Simple "required field" check used by the edit sheets.
String? _requiredField(String? value) => (value == null || value.trim().isEmpty)
    ? LocaleCubit.strings.fieldRequired
    : null;

/// Text style from the shared font (AppTextStyles.fontAr).
TextStyle _text(double size,
        {bool bold = false, Color color = AppColors.textPrimary}) =>
    TextStyle(
      fontFamily: AppTextStyles.fontAr,
      fontSize: size,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: color,
    );

/// White → mint card with a teal border (same look as the other screens).
final _cardDecoration = BoxDecoration(
  gradient: AppColors.cardGradient,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppColors.cardBorder),
);

/// "123" -> "١٢٣" (the design shows Arabic digits for dates and numbers).
String _arDigits(String value) {
  // الأرقام العربية في الواجهة العربية بس، الإنجليزي بيفضل أرقام عادية
  if (LocaleCubit.current.languageCode != 'ar') return value;
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  for (int i = 0; i < 10; i++) {
    value = value.replaceAll('$i', digits[i]);
  }
  return value;
}

const _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const _monthsEn = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _monthName(int month) =>
    (LocaleCubit.current.languageCode == 'ar' ? _months : _monthsEn)[month - 1];

/// "١٥ مارس ١٩٩٠ (٣٦ سنة)"
String _birthText(PatientProfileModel p) {
  final d = p.birthDate;
  return _arDigits(
      LocaleCubit.strings.yearsOld(d.day, _monthName(d.month), d.year, p.age));
}

/// الملف الشخصي
class PatientProfileScreen extends StatelessWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PatientProfileCubit()..loadProfile(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  void _onLoggedOut(BuildContext context) {
    AppToast.show(context, AppLocalizations.of(context)!.signedOut);
    Get.offAll(() => const LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            bottom: false,
            child: BlocConsumer<PatientProfileCubit, PatientProfileState>(
              listener: (context, state) {
                if (state.status == PatientProfileStatus.loggedOut) {
                  _onLoggedOut(context);
                }
              },
              builder: (context, state) {
                if (state.status == PatientProfileStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (state.status == PatientProfileStatus.error ||
                    state.profile == null) {
                  return ErrorState(
                    message: state.message ??
                        AppLocalizations.of(context)!
                            .anErrorOccurredWhileLoading,
                    onRetry: context.read<PatientProfileCubit>().loadProfile,
                  );
                }
                return _Content(profile: state.profile!);
              },
            ),
          ),
        ),
        bottomNavigationBar: const PatientBottomNav(currentIndex: 3),
      ),
    );
  }
}

/// Which section is being edited inline (only one at a time, like the design).
enum _EditSection { none, personal, medical }

class _Content extends StatefulWidget {
  final PatientProfileModel profile;

  const _Content({required this.profile});

  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState extends State<_Content> {
  // لو المعلومات الطبية لسه فاضية (حساب جديد) بنفتح التعديل علطول،
  // المريض يكتب ويدوس حفظ. بعد كده بيعدّل من زرار "تعديل".
  late _EditSection _editing = _medicalIsEmpty(widget.profile)
      ? _EditSection.medical
      : _EditSection.none;

  static bool _medicalIsEmpty(PatientProfileModel p) =>
      p.bloodType.isEmpty && p.height <= 0 && p.weight <= 0;

  void _startEdit(_EditSection section) {
    if (_editing != _EditSection.none) {
      AppToast.show(
          context, AppLocalizations.of(context)!.saveOrCancelTheCurrent);
      return;
    }
    setState(() => _editing = section);
  }

  void _stopEdit({bool saved = false}) {
    if (!mounted) return;
    setState(() => _editing = _EditSection.none);
    if (saved)
      AppToast.show(context, AppLocalizations.of(context)!.changesSaved);
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final cubit = context.read<PatientProfileCubit>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text(AppLocalizations.of(context)!.profile,
            style: _text(26, bold: true, color: AppColors.primary)),
        const SizedBox(height: 16),
        _HeaderCard(profile: profile),
        const SizedBox(height: 24),
        _SectionHeader(
          title: AppLocalizations.of(context)!.personalInformation,
          editing: _editing == _EditSection.personal,
          onEdit: () => _startEdit(_EditSection.personal),
        ),
        const SizedBox(height: 12),
        if (_editing == _EditSection.personal)
          _PersonalEditCard(
            profile: profile,
            onCancel: _stopEdit,
            onSave: (name, phone, birthDate, city) async {
              await cubit.updatePersonalInfo(
                fullName: name,
                phone: phone,
                birthDate: birthDate,
                city: city,
              );
              _stopEdit(saved: true);
            },
          )
        else
          _PersonalInfoCard(profile: profile),
        const SizedBox(height: 24),
        _SectionHeader(
          title: AppLocalizations.of(context)!.medicalInformation,
          editing: _editing == _EditSection.medical,
          onEdit: () => _startEdit(_EditSection.medical),
        ),
        const SizedBox(height: 12),
        if (_editing == _EditSection.medical)
          _MedicalEditCard(
            profile: profile,
            onCancel: _stopEdit,
            onSave: (bloodType, height, weight, diseases) async {
              await cubit.updateMedicalInfo(
                bloodType: bloodType,
                height: height,
                weight: weight,
                chronicDiseases: diseases,
              );
              _stopEdit(saved: true);
            },
          )
        else
          _MedicalInfo(profile: profile),
        const SizedBox(height: 24),
        _SectionHeader(title: AppLocalizations.of(context)!.settings),
        const SizedBox(height: 12),
        _SettingsCard(profile: profile),
        const SizedBox(height: 20),
        Center(
          child: Text(
            AppLocalizations.of(context)!.tabibakVersion100,
            style: _text(13, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Header card ─────────────────────────

class _HeaderCard extends StatelessWidget {
  final PatientProfileModel profile;

  const _HeaderCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 145,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                // Teal band with a soft decorative circle.
                Container(
                  height: 80,
                  clipBehavior: Clip.hardEdge,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                  ),
                  child: Stack(
                    children: [
                      PositionedDirectional(
                        top: -40,
                        end: -30,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: .08),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                    top: 25,
                    child: _Avatar(
                      initial: profile.initial,
                      photoPath: profile.photoPath,
                    )),
              ],
            ),
          ),
          Text(profile.fullName, style: _text(22, bold: true)),
          const SizedBox(height: 6),
          Text(
            profile.phone,
            textDirection: TextDirection.ltr,
            style: _text(15, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initial;
  final String? photoPath;

  const _Avatar({required this.initial, this.photoPath});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        children: [
          Container(
            width: 112,
            height: 112,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.tealLight],
              ),
              border: Border.all(color: Colors.white, width: 4),
            ),
            // Saved photo if there is one, otherwise the first letter.
            child: photoPath != null && File(photoPath!).existsSync()
                ? ClipOval(
                    child: Image.file(
                      File(photoPath!),
                      width: 104,
                      height: 104,
                      fit: BoxFit.cover,
                    ),
                  )
                : Text(initial,
                    style: _text(46, bold: true, color: Colors.white)),
          ),
          PositionedDirectional(
            bottom: 2,
            end: 2,
            child: GestureDetector(
              onTap: () => _showPhotoSheet(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondary,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.camera_alt_outlined,
                    size: 18, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Profile photo ─────────────────────────

enum _PhotoAction { camera, gallery, remove }

/// تعديل صورة الملف الشخصي — used by the camera icon on the avatar and by
/// the row in the settings section.
Future<void> _showPhotoSheet(BuildContext context) async {
  final cubit = context.read<PatientProfileCubit>();
  final hasPhoto = cubit.state.profile?.photoPath != null;

  final action = await showModalBottomSheet<_PhotoAction>(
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
            Text(AppLocalizations.of(context)!.editProfilePhoto,
                style: _text(22, bold: true)),
            const SizedBox(height: 12),
            _PhotoOption(
              icon: Icons.camera_alt_outlined,
              label: AppLocalizations.of(context)!.takeAPhotoWithThe2,
              onTap: () => Get.back(result: _PhotoAction.camera),
            ),
            _PhotoOption(
              icon: Icons.photo_library_outlined,
              label: AppLocalizations.of(context)!.chooseFromGallery,
              onTap: () => Get.back(result: _PhotoAction.gallery),
            ),
            if (hasPhoto)
              _PhotoOption(
                icon: Icons.delete_outline,
                label: AppLocalizations.of(context)!.deletePhoto,
                color: AppColors.error,
                onTap: () => Get.back(result: _PhotoAction.remove),
              ),
          ],
        ),
      ),
    ),
  );
  if (action == null) return; // sheet closed

  String? message;
  switch (action) {
    case _PhotoAction.camera:
      message = await cubit.changePhoto(ImageSource.camera);
    case _PhotoAction.gallery:
      message = await cubit.changePhoto(ImageSource.gallery);
    case _PhotoAction.remove:
      await cubit.removePhoto();
      message = AppLocalizations.of(context)!.photoDeleted;
  }
  if (message != null && context.mounted) AppToast.show(context, message);
}

/// One choice in the photo sheet.
class _PhotoOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _PhotoOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final isPrimary = color == AppColors.primary;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 22,
        backgroundColor:
            isPrimary ? AppColors.iconDisc : color.withValues(alpha: .08),
        child: Icon(icon, color: color),
      ),
      title: Text(label,
          style: _text(16,
              bold: true, color: isPrimary ? AppColors.textPrimary : color)),
      onTap: onTap,
    );
  }
}

// ───────────────────────── Shared small widgets ─────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onEdit;
  final bool editing; // shows "جاري التعديل" instead of "تعديل"

  const _SectionHeader({
    required this.title,
    this.onEdit,
    this.editing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: _text(20, bold: true))),
        if (onEdit != null)
          InkWell(
            onTap: editing ? null : onEdit,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    editing
                        ? AppLocalizations.of(context)!.editing
                        : AppLocalizations.of(context)!.edit,
                    style: _text(15, bold: true, color: AppColors.primary)),
                const SizedBox(width: 4),
                const Icon(Icons.edit_outlined,
                    size: 18, color: AppColors.primary),
              ],
            ),
          ),
      ],
    );
  }
}

class _IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;

  const _IconTile({
    required this.icon,
    this.color = AppColors.primary,
    this.background = AppColors.primarySoft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 22, color: color),
    );
  }
}

const _divider = Divider(height: 1, color: AppColors.divider);

// ───────────────────────── Personal info ─────────────────────────

class _PersonalInfoCard extends StatelessWidget {
  final PatientProfileModel profile;

  const _PersonalInfoCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: _cardDecoration,
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.person_outline,
            label: AppLocalizations.of(context)!.fullName,
            value: profile.fullName,
          ),
          _divider,
          _InfoRow(
            icon: Icons.phone_outlined,
            label: AppLocalizations.of(context)!.mobileNumber,
            value: profile.phone,
            ltrValue: true,
          ),
          _divider,
          _InfoRow(
            icon: Icons.mail_outline,
            label: AppLocalizations.of(context)!.email,
            note: AppLocalizations.of(context)!.cannotBeEdited,
            value: profile.email,
            ltrValue: true,
          ),
          _divider,
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: AppLocalizations.of(context)!.dateOfBirth,
            value: _birthText(profile),
          ),
          _divider,
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: AppLocalizations.of(context)!.governorateCity,
            value: LocaleCubit.dv(profile.city),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? note;
  final bool ltrValue; // phone and email are written left to right

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.note,
    this.ltrValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          _IconTile(icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _text(13, color: AppColors.textSecondary)),
                    ),
                    if (note != null) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(note!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _text(12, color: AppColors.textSecondary)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  textDirection: ltrValue ? TextDirection.ltr : null,
                  style: _text(17, bold: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Medical info ─────────────────────────

class _MedicalInfo extends StatelessWidget {
  final PatientProfileModel profile;

  const _MedicalInfo({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _MedicalBox(
                icon: Icons.water_drop,
                value: profile.bloodType.isEmpty ? '—' : profile.bloodType,
                label: AppLocalizations.of(context)!.bloodType,
                highlight: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MedicalBox(
                icon: Icons.height,
                value: profile.height > 0
                    ? AppLocalizations.of(context)!
                        .cm(_arDigits('${profile.height}'))
                    : '—',
                label: AppLocalizations.of(context)!.height,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MedicalBox(
                icon: Icons.monitor_weight_outlined,
                value: profile.weight > 0
                    ? AppLocalizations.of(context)!
                        .kg(_arDigits('${profile.weight}'))
                    : '—',
                label: AppLocalizations.of(context)!.weight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ChronicDiseasesCard(diseases: profile.chronicDiseases),
      ],
    );
  }
}

class _MedicalBox extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool highlight; // blood type is shown bigger

  const _MedicalBox({
    required this.icon,
    required this.value,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: _cardDecoration,
      child: Column(
        children: [
          Icon(icon, size: 26, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            value,
            textDirection: highlight ? TextDirection.ltr : null,
            style: highlight
                ? _text(22, bold: true)
                : _text(15, bold: true, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(label, style: _text(14, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _ChronicDiseasesCard extends StatelessWidget {
  final List<String> diseases;

  const _ChronicDiseasesCard({required this.diseases});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.favorite_border,
                  size: 22, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(AppLocalizations.of(context)!.chronicConditions,
                  style: _text(16, bold: true)),
            ],
          ),
          const SizedBox(height: 12),
          if (diseases.isEmpty)
            Text(AppLocalizations.of(context)!.noChronicConditions,
                style: _text(14, color: AppColors.textSecondary))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: diseases
                  .map(
                    (disease) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(disease, style: _text(14, bold: true)),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

// ───────────────────────── Settings ─────────────────────────

class _SettingsCard extends StatelessWidget {
  final PatientProfileModel profile;

  const _SettingsCard({required this.profile});

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      barrierColor: AppColors.overlay,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _IconTile(
                icon: Icons.logout,
                color: AppColors.error,
                background: AppColors.error.withValues(alpha: .08),
              ),
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context)!.signOut,
                  style: _text(20, bold: true)),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.youWillNeedToSign,
                textAlign: TextAlign.center,
                style: _text(14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      child: Text(AppLocalizations.of(context)!.cancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Get.back(result: true),
                      child: Text(AppLocalizations.of(context)!.signOut2),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true && context.mounted) {
      context.read<PatientProfileCubit>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: _cardDecoration,
      child: Column(
        children: [
          _SettingRow(
            icon: Icons.language,
            title: AppLocalizations.of(context)!.language,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    context.watch<LocaleCubit>().isArabic
                        ? 'العربية'
                        : 'English',
                    style: _text(14, color: AppColors.textSecondary)),
                const SizedBox(width: 4),
                Switch.adaptive(
                  value: context.watch<LocaleCubit>().isArabic,
                  activeColor: AppColors.primary,
                  onChanged: (v) {
                    context.read<LocaleCubit>().setLanguage(v ? 'ar' : 'en');
                    context.read<PatientProfileCubit>().setLanguage(v);
                  },
                ),
              ],
            ),
          ),
          _divider,
          _SettingRow(
            icon: Icons.logout,
            title: AppLocalizations.of(context)!.signOut2,
            color: AppColors.error,
            iconBackground: AppColors.error.withValues(alpha: .08),
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color color;
  final Color iconBackground;

  const _SettingRow({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.color = AppColors.textPrimary,
    this.iconBackground = AppColors.primarySoft,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            _IconTile(
              icon: icon,
              color: color == AppColors.textPrimary ? AppColors.primary : color,
              background: iconBackground,
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Text(title, style: _text(16, bold: true, color: color))),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Inline editing ─────────────────────────

/// "إلغاء" + "حفظ التغييرات" at the bottom of an edit card.
class _EditActions extends StatelessWidget {
  final bool saving;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final String? saveLabel;

  const _EditActions({
    this.saveLabel,
    required this.saving,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: saving ? null : onCancel,
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: saving ? null : onSave,
            child: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : Text(saveLabel ?? AppLocalizations.of(context)!.saveChanges),
          ),
        ),
      ],
    );
  }
}

/// البيانات الشخصية — edit mode.
class _PersonalEditCard extends StatefulWidget {
  final PatientProfileModel profile;
  final VoidCallback onCancel;
  final Future<void> Function(
      String fullName, String phone, DateTime birthDate, String city) onSave;

  const _PersonalEditCard({
    required this.profile,
    required this.onCancel,
    required this.onSave,
  });

  @override
  State<_PersonalEditCard> createState() => _PersonalEditCardState();
}

class _PersonalEditCardState extends State<_PersonalEditCard> {
  // Same list as the design.
  static const _cities = [
    'القاهرة، مدينة نصر',
    'القاهرة، المعادي',
    'الجيزة، الدقي',
    'الإسكندرية',
    'المنصورة',
    'طنطا',
    'أسيوط',
  ];

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late DateTime _birthDate = widget.profile.birthDate;
  late String _city = widget.profile.city;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate.isAfter(now) ? now : _birthDate,
      firstDate: DateTime(now.year - 120),
      lastDate: now, // no birth dates in the future
      helpText: AppLocalizations.of(context)!.dateOfBirth,
      cancelText: AppLocalizations.of(context)!.cancel,
      confirmText: AppLocalizations.of(context)!.done,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await widget.onSave(
        _name.text.trim(), _phone.text.trim(), _birthDate, _city);
  }

  @override
  Widget build(BuildContext context) {
    // Keep the saved city in the list even if it is not one of the options.
    final cities = [
      if (!_cities.contains(widget.profile.city)) widget.profile.city,
      ..._cities,
    ];
    final d = _birthDate;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomTextField(
              label: AppLocalizations.of(context)!.fullName,
              controller: _name,
              prefixIcon: Icons.person_outline,
              validator: _requiredField,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: AppLocalizations.of(context)!.mobileNumber,
              controller: _phone,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              validator: _requiredField,
            ),
            // Email can't be edited, so it stays as a normal row.
            _InfoRow(
              icon: Icons.mail_outline,
              label: AppLocalizations.of(context)!.email,
              note: AppLocalizations.of(context)!.cannotBeEdited,
              value: widget.profile.email,
              ltrValue: true,
            ),
            InkWell(
              onTap: _pickBirthDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.dateOfBirth,
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  suffixIcon: Icon(Icons.edit_calendar_outlined),
                ),
                child: Text(
                  _arDigits('${d.day} ${_monthName(d.month)} ${d.year}'),
                  style: _text(16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _city,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.governorateCity,
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: [
                for (final city in cities)
                  DropdownMenuItem(
                      value: city,
                      child: Text(LocaleCubit.dv(city), style: _text(15))),
              ],
              onChanged: (value) => setState(() => _city = value ?? _city),
            ),
            const SizedBox(height: 16),
            _EditActions(
              saving: _saving,
              onCancel: widget.onCancel,
              onSave: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// المعلومات الطبية — edit mode.
class _MedicalEditCard extends StatefulWidget {
  final PatientProfileModel profile;
  final VoidCallback onCancel;
  final Future<void> Function(
      String bloodType, int height, int weight, List<String> diseases) onSave;

  const _MedicalEditCard({
    required this.profile,
    required this.onCancel,
    required this.onSave,
  });

  @override
  State<_MedicalEditCard> createState() => _MedicalEditCardState();
}

class _MedicalEditCardState extends State<_MedicalEditCard> {
  // Same order as the design.
  static const _bloodTypes = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  final _formKey = GlobalKey<FormState>();
  late String? _bloodType = _bloodTypes.contains(widget.profile.bloodType)
      ? widget.profile.bloodType
      : null;
  late final _height = TextEditingController(
      text: widget.profile.height > 0 ? '${widget.profile.height}' : '');
  late final _weight = TextEditingController(
      text: widget.profile.weight > 0 ? '${widget.profile.weight}' : '');
  final _newDisease = TextEditingController();
  late final List<String> _diseases = [...widget.profile.chronicDiseases];
  bool _saving = false;
  // أول مرة بيملا فيها المعلومات الطبية = "حفظ"، بعد كده = "حفظ التغييرات".
  late final bool _firstFill = widget.profile.bloodType.isEmpty &&
      widget.profile.height <= 0 &&
      widget.profile.weight <= 0;

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    _newDisease.dispose();
    super.dispose();
  }

  // Same limits as the design: height 50–250 cm, weight 2–300 kg.
  String? _heightValidator(String? value) {
    final n = int.tryParse(value ?? '');
    return (n == null || n < 50 || n > 250)
        ? AppLocalizations.of(context)!.heightFrom50To250
        : null;
  }

  String? _weightValidator(String? value) {
    final n = int.tryParse(value ?? '');
    return (n == null || n < 2 || n > 300)
        ? AppLocalizations.of(context)!.weightFrom2To300
        : null;
  }

  void _addDisease() {
    final text = _newDisease.text.trim();
    if (text.isEmpty) return;
    if (_diseases.contains(text)) {
      AppToast.show(
          context, AppLocalizations.of(context)!.thisConditionIsAlreadyAdded);
      return;
    }
    setState(() => _diseases.add(text));
    _newDisease.clear();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      AppToast.show(
          context, AppLocalizations.of(context)!.completeBloodTypeHeightAnd);
      return;
    }
    setState(() => _saving = true);
    await widget.onSave(
      _bloodType!,
      int.parse(_height.text),
      int.parse(_weight.text),
      _diseases,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _bloodType,
              validator: (v) => v == null
                  ? AppLocalizations.of(context)!.chooseBloodType
                  : null,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.bloodType,
                prefixIcon: Icon(Icons.water_drop_outlined),
              ),
              items: [
                for (final type in _bloodTypes)
                  DropdownMenuItem(
                    value: type,
                    child: Text(type,
                        textDirection: TextDirection.ltr, style: _text(15)),
                  ),
              ],
              onChanged: (value) => setState(() => _bloodType = value),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomTextField(
                    label: AppLocalizations.of(context)!.height,
                    controller: _height,
                    suffixText: AppLocalizations.of(context)!.cm2,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: _heightValidator,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomTextField(
                    label: AppLocalizations.of(context)!.weight,
                    controller: _weight,
                    suffixText: AppLocalizations.of(context)!.kg2,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: _weightValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.chronicConditions,
                style: _text(16, bold: true)),
            const SizedBox(height: 8),
            if (_diseases.isEmpty)
              Text(AppLocalizations.of(context)!.noChronicConditions,
                  style: _text(14, color: AppColors.textSecondary))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final disease in _diseases)
                    Chip(
                      label: Text(disease, style: _text(14, bold: true)),
                      backgroundColor: AppColors.primarySoft,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      deleteIconColor: AppColors.primary,
                      onDeleted: () =>
                          setState(() => _diseases.remove(disease)),
                    ),
                ],
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: AppLocalizations.of(context)!.addAChronicCondition,
                    hint: AppLocalizations.of(context)!.exampleDiabetes,
                    controller: _newDisease,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addDisease(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(80, 54),
                  ),
                  onPressed: _addDisease,
                  child: Text(AppLocalizations.of(context)!.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _EditActions(
              saveLabel: _firstFill
                  ? AppLocalizations.of(context)!.save
                  : AppLocalizations.of(context)!.saveChanges,
              saving: _saving,
              onCancel: widget.onCancel,
              onSave: _save,
            ),
          ],
        ),
      ),
    );
  }
}
