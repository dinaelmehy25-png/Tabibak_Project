import 'dart:async';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/file_picker_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../models/doctor_publish_model.dart';
import '../../models/edit_doctor_profile/doctor_profile_demo.dart';
import '../../models/edit_doctor_profile/doctor_profile_model.dart';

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

  Future<void> load(String doctorId) async {
    _doctorId = doctorId;
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      if (!_box.containsKey(_key)) {
        await _box.put(_key, DoctorProfileDemo.profile(doctorId).toMap());
      }
      final profile = DoctorProfileModel.fromMap(
          Map<String, dynamic>.from(_box.get(_key) as Map));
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
      _say('تعذّر تحميل البيانات', status: ProfileStatus.failure);
    }
  }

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

  // ── Certificate (file_picker) ───────────────────────────────────────────
  /// Only the name/size are kept for now.
  /// TODO: upload the file to Firebase Storage and keep its URL.
  Future<void> pickCertificate() async {
    final r = await _picker.pickDocumentInfo();
    if (r.error != null) return _say(r.error!);
    if (r.name == null) return; // user cancelled
    edit((p) => p.copyWith(
          certificateNote: 'تم اختيار شهادة جديدة · قيد المراجعة ⏳',
          certificateFileName: r.name,
          certificateFileSize: r.size,
        ));
  }

  // ── Save / cancel ───────────────────────────────────────────────────────
  Future<void> save() async {
    final draft = state.draft;
    if (draft == null || state.saving) return;
    if (!state.changed) {
      _say('لا توجد تغييرات للحفظ');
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
      _say('تم حفظ التعديلات');
      // نشر بيانات الدكتور (الاسم والتخصص والسعر والعنوان) على Firestore
      // عشان تظهر للمرضى في دليل الأطباء وشاشة الحجز. فشل النشر صامت.
      unawaited(DoctorPublishModel.publish());
    } catch (_) {
      emit(state.copyWith(saving: false));
      _say('تعذّر حفظ التعديلات');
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
    _say('تم إلغاء التغييرات');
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