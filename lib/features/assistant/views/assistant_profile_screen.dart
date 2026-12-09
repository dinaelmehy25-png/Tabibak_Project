   import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/localization/locale_cubit.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../core/constants/app_colors.dart';
import '../../../core/storage/hive_service.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validator_extension.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_loading.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/section_card.dart';
import '../../auth/views/login_screen.dart';
import '../cubit/assistant_profile_logic/assistant_profile_cubit.dart';
import '../../../l10n/app_localizations.dart';

/// الملف الشخصي للمساعد (على تصميم ملف المريض من غير القسم الطبي).
/// بتتفتح من دايرة الصورة جنب «أهلاً بك» في الهوم.
class AssistantProfileScreen extends StatelessWidget {
  const AssistantProfileScreen({super.key, this.onLoggedOut});

  /// بعد تسجيل الخروج. لما شاشة الدخول تتدمج مرر هنا: () => Get.offAll(() => const LoginScreen()).
  /// لو مفيش، بنروح لشاشة تسجيل الدخول (LoginScreen).
  final VoidCallback? onLoggedOut;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AssistantProfileCubit()..load(),
      child: _ProfileView(onLoggedOut: onLoggedOut),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView({this.onLoggedOut});

  final VoidCallback? onLoggedOut;

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _governorate = TextEditingController();
  final _city = TextEditingController();
  final _email = TextEditingController();
  final _birthC = TextEditingController();
  String _birth = '';
  bool _filled = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _governorate.dispose();
    _city.dispose();
    _email.dispose();
    _birthC.dispose();
    super.dispose();
  }

  /// بنملا الحقول من الحالة المحفوظة (أول مرة، وبعد الإلغاء/الحفظ).
  void _fill(AssistantProfileLoaded s) {
    final p = s.profile;
    _name.text = p.name;
    _phone.text = p.phone;
    _governorate.text = p.governorate;
    _city.text = p.city;
    _birth = p.birthDate;
    _birthC.text = p.birthDate;
    _email.text = p.email;
  }

  Future<void> _pickBirth() async {
    final initial = DateTime.tryParse(_birth) ?? DateTime(2000);
    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (d != null) {
      setState(() {
        _birth = DateFormat('yyyy-MM-dd', 'en').format(d);
        _birthC.text = _birth;
      });
    }
  }

  Future<void> _save(AssistantProfileCubit cubit) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final msg = await cubit.save(
      name: _name.text,
      phone: _phone.text,
      birthDate: _birth,
      governorate: _governorate.text,
      city: _city.text,
    );
    if (mounted) AppToast.show(context, msg);
  }

  Future<void> _photoOptions(AssistantProfileCubit cubit, bool hasPhoto) async {
    await showAppBottomSheet<void>(
      context,
      title: AppLocalizations.of(context)!.editProfilePhoto,
      actions: [
        CustomButton(
          label: AppLocalizations.of(context)!.takeAPhotoWithThe2,
          height: 48,
          onPressed: () async {
            Navigator.of(context).pop();
            final msg = await cubit.pickPhoto(source: ImageSource.camera);
            if (msg != null && mounted) AppToast.show(context, msg);
          },
        ),
        CustomButton(
          label: AppLocalizations.of(context)!.chooseFromGallery,
          variant: ButtonVariant.outline,
          height: 48,
          onPressed: () async {
            Navigator.of(context).pop();
            final msg = await cubit.pickPhoto();
            if (msg != null && mounted) AppToast.show(context, msg);
          },
        ),
        if (hasPhoto)
          CustomButton(
            label: AppLocalizations.of(context)!.deletePhoto,
            variant: ButtonVariant.outline,
            height: 48,
            onPressed: () {
              Navigator.of(context).pop();
              cubit.removePhoto();
            },
          ),
      ],
    );
  }

  Future<void> _logout(AssistantProfileCubit cubit) async {
    final confirmed = await showAppBottomSheet<bool>(
      context,
      title: AppLocalizations.of(context)!.signOut2,
      message: AppLocalizations.of(context)!.youWillBeLoggedOut,
      actions: [
        Builder(
          builder: (ctx) => CustomButton(
            label: AppLocalizations.of(context)!.signOut2,
            variant: ButtonVariant.danger,
            height: 48,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ),
        Builder(
          builder: (ctx) => CustomButton(
            label: AppLocalizations.of(context)!.cancel,
            variant: ButtonVariant.outline,
            height: 48,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
        ),
      ],
    );
    if (confirmed != true) return;
    final ok = await cubit.logout();
    if (!mounted) return;
    if (!ok) {
      AppToast.show(context, AppLocalizations.of(context)!.couldNotLogOutPlease);
      return;
    }
    if (widget.onLoggedOut != null) {
      widget.onLoggedOut!();
    } else {
      Get.offAll(() => const LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AssistantProfileCubit>();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppTopBar(title: AppLocalizations.of(context)!.profile),
      body: BlocConsumer<AssistantProfileCubit, AssistantProfileState>(
        listenWhen: (a, b) =>
            b is AssistantProfileLoaded &&
            (a is! AssistantProfileLoaded || (a.editing && !b.editing) || !_filled),
        listener: (context, state) {
          if (state is AssistantProfileLoaded) {
            setState(() {
              _fill(state);
              _filled = true;
            });
          }
        },
        builder: (context, state) {
          if (state is! AssistantProfileLoaded) return const FullScreenLoading();
          // أول مرة: الكيوبت بيكون خلّص load قبل ما الـ listener يشتغل، فنملا الحقول هنا
          if (!_filled) {
            _fill(state);
            _filled = true;
          }
          final avatar = state.profile.avatarPath;
          final ed = state.editing;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: [
                // ═══ الهيدر: الصورة والاسم والموبايل ═══
                SectionCard(
                  child: Column(children: [
                    GestureDetector(
                      onTap: () => _photoOptions(cubit, avatar != null),
                      child: Stack(clipBehavior: Clip.none, children: [
                        AppAvatar(
                          size: 96,
                          initials: state.profile.name.isEmpty ? null : state.profile.name.substring(0, 1),
                          image: avatar == null ? null : FileImage(File(avatar)),
                        ),
                        PositionedDirectional(
                          bottom: -2,
                          end: -2,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                                color: AppColors.primary, shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    Text(state.profile.name.isEmpty ? AppLocalizations.of(context)!.assistant : state.profile.name, style: AppTextStyles.h2),
                    if (state.profile.phone.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text('+20 ${state.profile.phone}',
                          textDirection: TextDirection.ltr, style: AppTextStyles.caption),
                    ],
                  ]),
                ),

                // ═══ البيانات الشخصية ═══
                _title(AppLocalizations.of(context)!.personalInformation,
                    trailing: ed
                        ? null
                        : RoundIconButton(
                            icon: Icons.edit_outlined, onPressed: cubit.startEdit)),
                CustomTextField(
                  label: AppLocalizations.of(context)!.fullName2,
                  controller: _name,
                  enabled: ed,
                  prefixIcon: Icons.person_outline,
                  textInputAction: TextInputAction.next,
                  validator: (v) => v.validateFullName,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: AppLocalizations.of(context)!.mobileNumber,
                  controller: _phone,
                  enabled: ed,
                  prefixIcon: Icons.phone_outlined,
                  suffixText: '+20',
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) => v.validateEgyptianPhone,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: AppLocalizations.of(context)!.email,
                  controller: _email,
                  enabled: false,
                  prefixIcon: Icons.mail_outline,
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: ed ? _pickBirth : null,
                  child: IgnorePointer(
                    child: CustomTextField(
                      label: AppLocalizations.of(context)!.dateOfBirth,
                      controller: _birthC,
                      enabled: ed,
                      prefixIcon: Icons.cake_outlined,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: CustomTextField(
                      label: AppLocalizations.of(context)!.governorate,
                      controller: _governorate,
                      enabled: ed,
                      prefixIcon: Icons.location_city_outlined,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomTextField(
                      label: AppLocalizations.of(context)!.city,
                      controller: _city,
                      enabled: ed,
                      prefixIcon: Icons.place_outlined,
                    ),
                  ),
                ]),

                // ═══ الطبيب المرتبط ═══
                // للعرض بس: المساعد يشوف هو مربوط بمين (بيتحفظ وقت الدخول).
                _title(AppLocalizations.of(context)!.linkedDoctor),
                SectionCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    const Icon(Icons.medical_services_outlined,
                        color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (HiveService.assistantDoctorName ?? '').trim().isNotEmpty
                                ? (HiveService.assistantDoctorName ?? '').trim()
                                : AppLocalizations.of(context)!.notLinkedToADoctor,
                            style: AppTextStyles.body
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          if ((HiveService.assistantDoctorId ?? '').trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              (HiveService.assistantDoctorId ?? '').trim(),
                              style: AppTextStyles.caption,
                              textDirection: TextDirection.ltr,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ]),
                ),

                // ═══ الإعدادات ═══
                _title(AppLocalizations.of(context)!.settings),
                SectionCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(children: [
                    // اللغة: بنحفظ الاختيار بس لحد ما ملف الترجمة يجهز
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        const Icon(Icons.language, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(AppLocalizations.of(context)!.language,
                              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: 'ar', label: Text('عربي')),
                            ButtonSegment(value: 'en', label: Text('EN')),
                          ],
                          selected: {context.watch<LocaleCubit>().state.languageCode},
                          onSelectionChanged: (v) {
                            context.read<LocaleCubit>().setLanguage(v.first);
                            cubit.setLanguage(v.first);
                            AppToast.show(context, AppLocalizations.of(context)!.languageSaved);
                          },
                        ),
                      ]),
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    // تسجيل الخروج
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.logout, color: AppColors.error),
                      title: Text(AppLocalizations.of(context)!.signOut2,
                          style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700, color: AppColors.error)),
                      onTap: () => _logout(cubit),
                    ),
                  ]),
                ),

                // ═══ إلغاء / حفظ ═══
                if (ed) ...[
                  const SizedBox(height: 20),
                  Row(children: [
                    Expanded(
                      child: CustomButton(
                        label: AppLocalizations.of(context)!.cancel,
                        variant: ButtonVariant.outline,
                        height: 48,
                        onPressed: state.saving ? null : cubit.cancelEdit,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CustomButton(
                        label: AppLocalizations.of(context)!.save,
                        height: 48,
                        isLoading: state.saving,
                        onPressed: () => _save(cubit),
                      ),
                    ),
                  ]),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _title(String text, {Widget? trailing}) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12),
        child: Row(children: [
          Expanded(child: Text(text, style: AppTextStyles.h2)),
          if (trailing != null) trailing,
        ]),
      );
}