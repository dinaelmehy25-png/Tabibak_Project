 import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/storage/hive_service.dart';
import '../../models/assistant_profile_model.dart';
import '../../../../core/localization/locale_cubit.dart';

part 'assistant_profile_state.dart';

/// ملف المساعد الشخصي. التخزين كله في AssistantProfileModel (Hive).
/// لما الـ API يتوصل، بنبدّل الموديل بـ Dio هنا بس.
class AssistantProfileCubit extends Cubit<AssistantProfileState> {
  AssistantProfileCubit() : super(const AssistantProfileLoading());

  final _picker = ImagePicker();

  void load() {
    final user = _safeUser();
    emit(AssistantProfileLoaded(
      profile: AssistantProfileModel.load(
        fallbackName: user?.displayName,
        fallbackPhone: user?.phoneNumber,
        fallbackEmail: user?.email,
      ),
    ));
  }

  User? _safeUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  AssistantProfileLoaded? get _s {
    final s = state;
    return s is AssistantProfileLoaded ? s : null;
  }

  void startEdit() {
    final s = _s;
    if (s != null) emit(s.copyWith(editing: true));
  }

  /// إلغاء: نرجّع آخر حاجة اتحفظت.
  void cancelEdit() => load();

  /// بيرجّع رسالة للمستخدم.
  Future<String> save({
    required String name,
    required String phone,
    required String birthDate,
    required String governorate,
    required String city,
  }) async {
    final s = _s;
    if (s == null) return LocaleCubit.strings.couldNotLoadTheData2;
    emit(s.copyWith(saving: true));
    try {
      final updated = s.profile.copyWith(
        name: name.trim(),
        phone: phone.trim(),
        birthDate: birthDate,
        governorate: governorate.trim(),
        city: city.trim(),
      );
      await updated.save();
      emit(s.copyWith(profile: updated, editing: false, saving: false));
      return LocaleCubit.strings.dataSaved;
    } catch (_) {
      emit(s.copyWith(saving: false));
      return LocaleCubit.strings.couldNotSaveTheData;
    }
  }

  /// اختيار صورة من المعرض وحفظ مسارها محلياً (من غير رفع).
  Future<String?> pickPhoto({ImageSource source = ImageSource.gallery}) async {
    final s = _s;
    if (s == null) return null;
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 80,
      );
      if (picked == null) return null;
      await AssistantProfileModel.saveAvatar(picked.path);
      emit(s.copyWith(profile: s.profile.copyWith(avatarPath: picked.path)));
      return LocaleCubit.strings.photoChanged;
    } catch (_) {
      return LocaleCubit.strings.couldNotPickThePhoto;
    }
  }

  Future<void> removePhoto() async {
    final s = _s;
    if (s == null) return;
    await AssistantProfileModel.saveAvatar(null);
    emit(s.copyWith(profile: s.profile.copyWith(clearAvatar: true)));
  }

  Future<void> setNotifications(bool on) async {
    final s = _s;
    if (s == null) return;
    await s.profile.saveNotifications(on);
    emit(s.copyWith(profile: s.profile.copyWith(notificationsOn: on)));
  }

  /// بنحفظ الاختيار بس. ملف الترجمة هيتبني بعدين وساعتها اللغة تتطبق.
  Future<void> setLanguage(String code) async {
    final s = _s;
    if (s == null) return;
    await s.profile.saveLanguage(code);
    emit(s.copyWith(profile: s.profile.copyWith(language: code)));
  }

  /// واجهة وتحقق بس دلوقتي. الربط بـ Firebase بيتضاف هنا بعدين.
  Future<String> changePassword({required String oldPassword, required String newPassword}) async {
    // TODO(api): FirebaseAuth reauthenticateWithCredential ثم updatePassword.
    return LocaleCubit.strings.dataVerifiedThePasswordChange;
  }

  /// تسجيل الخروج. بيرجّع true لو نجح.
  Future<bool> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      return false;
    }
    await HiveService.logout();
    await AssistantProfileModel.clear();
    return true;
  }
}