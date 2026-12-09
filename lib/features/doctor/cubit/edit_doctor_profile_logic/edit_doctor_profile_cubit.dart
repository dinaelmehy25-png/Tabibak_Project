import 'dart:async';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/file_picker_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../auth/models/user_model.dart';
import '../../models/doctor_publish_model.dart';
import '../../models/edit_doctor_profile/doctor_profile_model.dart';
import '../../../../core/localization/locale_cubit.dart';

part 'edit_doctor_profile_state.dart';

/// Logic of the "edit doctor profile" screen.
/// Data lives in Hive (box `HiveService.doctors`):
///   profile:<doctorId> -> Map      photo:<doctorId> -> Uint8List (JPEG bytes)
class EditDoctorProfileCubit extends Cubit<EditDoctorProfileState> {
  EditDoctorProfileCubit({FilePickerService? picker})
      : _picker = picker ?? FilePickerService(),
        super(const EditDoctorProfileState());

  final FilePickerService _picker;
  String _doctorId = 'me';

  /// Photo as last saved (to restore it on cancel).
  Uint8List? _savedPhoto;

  Box get _box => HiveService.box(HiveService.doctors);
  String get _key => 'profile:$_doctorId';
  String get _photoKey => 'photo:$_doctorId';

  /// بيتأكد إن البروفايل المحفوظ بتاع الدكتور اللي داخل دلوقتي.
  /// لو الإيميل المحفوظ مختلف بيبني بروفايل جديد من بيانات التسجيل. الصورة
  /// والجدول بيتمسحوا بس مع المفتاح المشترك القديم 'me'، مش مع مفاتيح الـ
  /// uid (دي بتاعت نفس الحساب). لو مفيش مستخدم مبيغيّرش حاجة.
  /// اللوحة وشاشة البروفايل بيستخدموا نفس الدالة عشان الاسم يطلع واحد.
  static void syncWithCurrentUser(String doctorId) {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final rawUser = HiveService.box(HiveService.users).get(uid);
      if (rawUser is! Map) return;
      final user = UserModel.fromMap(rawUser);
      final box = HiveService.box(HiveService.doctors);
      final key = 'profile:$doctorId';
      final raw = box.get(key);
      if (raw is Map) {
        final saved = DoctorProfileModel.fromMap(Map<String, dynamic>.from(raw));
        if (saved.email.trim().toLowerCase() == user.email.trim().toLowerCase()) {
          return;
        }
      }
      final name = user.name.trim();
      final fresh = DoctorProfileModel(
        id: doctorId,
        name: name.startsWith('د') ? name : 'د. $name',
        phone: '',
        email: user.email,
        nationalId: '',
        gender: DoctorProfileOptions.genders.contains(user.gender)
            ? user.gender
            : DoctorProfileOptions.genders.first,
        specialty: user.specialty ?? DoctorProfileOptions.specialties.first,
        degree: user.degree ?? DoctorProfileOptions.degrees.first,
        licenseNumber: user.licenseNumber ?? '',
        consultationFee: 0,
        followUpFee: 0,
        clinicAddress: '',
      );
      box.put(key, fresh.toMap());
      // بنمسح الصورة والجدول بس مع المفتاح القديم المشترك 'me' (ممكن يكون
      // فعلًا بتاع حساب تاني على نفس الجهاز). المفاتيح المربوطة بالـ uid هي
      // بتاعت نفس الحساب، فالمسح هنا كان بيضيّع صورة الدكتور وجدوله كل ما
      // الإيميل المحفوظ يختلف عن إيميل الحساب (زي لما يكون اتخزّن بريد
      // تجريبي قديم) — وده كان بيكسر وصول صورة البروفايل للمرضى.
      if (doctorId == 'me') {
        box.delete('photo:$doctorId');
        box.delete('schedule:$doctorId');
      }
    } catch (_) {}
  }

  Future<void> load(String doctorId) async {
    // 'me' (الافتراضي القديم) بقت تعني uid بتاع الدكتور المسجل دخوله.
    _doctorId = doctorId == 'me'
        ? (FirebaseAuth.instance.currentUser?.uid ?? 'me')
        : doctorId;
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      if (!_box.containsKey(_key)) {
        // جهاز جديد: نحاول نسحب البروفايل المنشور من Firestore الأول.
        await DoctorPublishModel.pull();
      }
      syncWithCurrentUser(_doctorId);
      // مفيش بروفايل محفوظ ولا منشور: بروفايل فاضي بيكمله الدكتور بنفسه
      // (من غير أي بيانات وهمية).
      final rawProfile = _box.get(_key);
      final profile = rawProfile is Map
          ? DoctorProfileModel.fromMap(Map<String, dynamic>.from(rawProfile))
          : _emptyProfile(_doctorId);
      final raw = _box.get(_photoKey);
      _savedPhoto = raw is Uint8List ? raw : null;
      emit(state.copyWith(
        status: ProfileStatus.ready,
        saved: profile,
        draft: profile,
        photo: _savedPhoto,
        clearPhoto: _savedPhoto == null,
      ));
    } catch (_) {
      _say(LocaleCubit.strings.couldNotLoadTheData, status: ProfileStatus.failure);
    }
  }

  /// بروفايل فاضي (من غير بيانات وهمية) لحد ما الدكتور يكمّل بياناته.
  static DoctorProfileModel _emptyProfile(String id) => DoctorProfileModel(
        id: id,
        name: '',
        phone: '',
        email: '',
        nationalId: '',
        gender: '',
        specialty: '',
        degree: '',
        licenseNumber: '',
        consultationFee: 0,
        followUpFee: 0,
        clinicAddress: '',
      );

  // ── Editing ─────────────────────────────────────────────────────────────
  /// Update any field: `cubit.edit((p) => p.copyWith(name: value));`
  void edit(DoctorProfileModel Function(DoctorProfileModel p) update) {
    final draft = state.draft;
    if (draft == null) return;
    emit(state.copyWith(draft: update(draft)));
  }

  void addTag(String tag) {
    final draft = state.draft;
    final clean = tag.trim();
    if (draft == null || clean.isEmpty || draft.subSpecialties.contains(clean)) {
      return;
    }
    emit(state.copyWith(
        draft: draft.copyWith(subSpecialties: [...draft.subSpecialties, clean])));
  }

  void removeTag(String tag) {
    final draft = state.draft;
    if (draft == null) return;
    emit(state.copyWith(
        draft: draft.copyWith(
            subSpecialties:
                draft.subSpecialties.where((t) => t != tag).toList())));
  }

  // ── Photo (image_picker) ────────────────────────────────────────────────
  Future<void> pickPhoto(ImageSource source) async {
    final r = await _picker.pickImageBytes(source: source);
    if (r.error != null) return _say(r.error!);
    final bytes = r.bytes;
    if (bytes == null) return; // user cancelled
    emit(state.copyWith(photo: bytes, photoVersion: state.photoVersion + 1));
  }

  void removePhoto() {
    if (state.photo == null) return;
    emit(state.copyWith(clearPhoto: true, photoVersion: state.photoVersion + 1));
  }

  // ── Save / cancel ───────────────────────────────────────────────────────
  Future<void> save() async {
    final draft = state.draft;
    if (draft == null || state.saving) return;
    if (!state.changed) {
      // مفيش تعديلات جديدة، بس نعيد النشر على Firestore برضه عشان أي تحديث
      // في طريقة النشر (زي صورة البروفايل) يوصل حتى من غير ما نغيّر حاجة.
      unawaited(DoctorPublishModel.publish());
      _say(LocaleCubit.strings.noChangesToSave);
      return;
    }
    emit(state.copyWith(saving: true));
    try {
      await _box.put(_key, draft.toMap());
      final photo = state.photo;
      if (photo == null) {
        await _box.delete(_photoKey);
      } else {
        await _box.put(_photoKey, photo);
      }
      _savedPhoto = photo;
      emit(state.copyWith(
        saved: draft,
        saving: false,
        savedPhotoVersion: state.photoVersion,
      ));
      _say(LocaleCubit.strings.changesSaved2);
      // نشر بيانات الدكتور (الاسم والتخصص والسعر والعنوان) على Firestore
      // عشان تظهر للمرضى في دليل الأطباء وشاشة الحجز. فشل النشر صامت.
      unawaited(DoctorPublishModel.publish());
    } catch (_) {
      emit(state.copyWith(saving: false));
      _say(LocaleCubit.strings.couldNotSaveTheChanges);
    }
  }

  void cancel() {
    final saved = state.saved;
    if (saved == null || !state.changed) return;
    emit(state.copyWith(
      draft: saved,
      photo: _savedPhoto,
      clearPhoto: _savedPhoto == null,
      photoVersion: state.savedPhotoVersion,
      formVersion: state.formVersion + 1,
    ));
    _say(LocaleCubit.strings.changesCancelled);
  }

  /// تبديل اللغة (شكل فقط حاليا).
  void setLanguage(bool isArabic) => emit(state.copyWith(isArabic: isArabic));

  /// Show a message from the UI (e.g. validation failed).
  void notify(String text) => _say(text);

  void _say(String text, {ProfileStatus? status}) {
    emit(state.copyWith(
        status: status, message: text, messageId: state.messageId + 1));
  }
}