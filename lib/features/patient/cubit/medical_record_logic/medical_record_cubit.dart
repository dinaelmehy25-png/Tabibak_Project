import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/clinic_sync_service.dart';
import '../../../../core/services/file_picker_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../models/medical_record_model.dart';
import 'medical_record_state.dart';

class MedicalRecordsCubit extends Cubit<MedicalRecordsState> {
  MedicalRecordsCubit({FilePickerService? picker})
      : _picker = picker ?? FilePickerService(),
        super(const MedicalRecordsState());

  final FilePickerService _picker;

  /// Loads the records saved in Hive.
  /// On the very first run nothing is saved yet, so we save the fake list
  /// defined at the bottom of this file.
  /// TODO(backend): load from PatientRepository once it is implemented.
  Future<void> load() async {
    emit(state.copyWith(status: MedicalRecordsStatus.loading));
    try {
      List<MedicalRecordModel>? records = HiveService.getMedicalRecords();
      if (records == null) {
        records = _fakeRecords();
        await HiveService.saveMedicalRecords(records);
      }
      if (isClosed) return;
      emit(state.copyWith(
          status: MedicalRecordsStatus.loaded, records: records));
      // نشر السجل على Firestore عشان الدكتور يشوفه من شاشة سجلات المرضى.
      _pushToFirestore();
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
          status: MedicalRecordsStatus.error,
          errorMessage: 'تعذر تحميل المستندات'));
    }
  }

  void setCategory(RecordCategory? category) =>
      emit(state.copyWith(category: category, clearCategory: category == null));

  void setSort(RecordSort sort) => emit(state.copyWith(sort: sort));

  void search(String text) => emit(state.copyWith(query: text.trim()));

  /// Doctors shown in the share sheet.
  /// TODO(backend): load the patient's doctors from the API.
  static const shareDoctors = ['د. أحمد حسام', 'د. سارة منصور'];

  /// Shares the record with [doctor]. Pass null to stop sharing.
  Future<void> share(String id, String? doctor) async {
    final updated = state.records
        .map((r) => r.id == id
            ? r.copyWith(sharedWith: doctor, clearSharedWith: doctor == null)
            : r)
        .toList();
    emit(state.copyWith(records: updated));
    await HiveService.saveMedicalRecords(updated);
    _pushToFirestore();
  }

  Future<void> delete(String id) async {
    emit(state.copyWith(
        records: state.records.where((r) => r.id != id).toList()));
    await HiveService.deleteMedicalRecord(id);
    _pushToFirestore();
  }

  /// Both return a message to show (success or error), or null if the
  /// patient cancelled the picker.
  Future<String?> pickFromDevice() => _add(() => _picker.pickDocument());

  Future<String?> pickFromCamera() =>
      _add(() => _picker.pickImage(source: ImageSource.camera));

  Future<String?> _add(Future<PickedFileResult> Function() pick) async {
    try {
      final result = await pick();
      if (result.error != null) return result.error;
      final file = result.file;
      if (file == null) return null; // user cancelled

      emit(state.copyWith(uploading: true)); // "جارٍ رفع الملف..."
      // TODO(backend): upload the file to the server here.
      final name = file.path.split(RegExp(r'[\\/]')).last;
      final record = MedicalRecordModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: name,
        category: state.category ?? RecordCategory.labs,
        fileType: name.toLowerCase().endsWith('.pdf')
            ? RecordFileType.pdf
            : RecordFileType.image,
        date: DateTime.now(),
        filePath: file.path, // so the file can be previewed later
      );
      await HiveService.addMedicalRecord(record);
      if (isClosed) return null;
      emit(state
          .copyWith(records: [record, ...state.records], uploading: false));
      _pushToFirestore();
      return 'تم رفع المستند بنجاح ✅';
    } catch (_) {
      if (!isClosed) emit(state.copyWith(uploading: false));
      return 'تعذر رفع الملف';
    }
  }

  /// نشر سجل المريض (بياناته المختصرة + مستنداته) على Firestore عشان
  /// الدكتور يشوفه من شاشة سجلات المرضى. فشل الشبكة صامت — النسخة المحلية
  /// في Hive هي الأساس.
  void _pushToFirestore() {
    try {
      final profile = HiveService.getPatientProfile();
      var age = 0;
      if (profile != null) {
        final now = DateTime.now();
        age = now.year - profile.birthDate.year;
        if (now.month < profile.birthDate.month ||
            (now.month == profile.birthDate.month &&
                now.day < profile.birthDate.day)) {
          age--;
        }
      }
      unawaited(ClinicSyncService.pushPatientRecord(
        patient: {
          'id': ClinicSyncService.patientKey,
          'name': profile?.fullName ?? '',
          'age': age,
          'gender': '',
          'conditions': profile?.chronicDiseases ?? const <String>[],
          'allergies': const <String>[],
        },
        docs: [
          for (final r in HiveService.getMedicalRecords() ??
              const <MedicalRecordModel>[])
            r.toMap(),
        ],
      ));
    } catch (_) {
      // الفشل صامت: أول تغيير جاي هيحاول ينشر تاني
    }
  }
}

List<MedicalRecordModel> _fakeRecords() => [
      MedicalRecordModel(
        id: '1',
        title: 'صورة دم كاملة CBC - معمل المختبر',
        category: RecordCategory.labs,
        fileType: RecordFileType.pdf,
        date: DateTime(2026, 10, 5),
        sharedWith: 'د. أحمد حسام',
      ),
      MedicalRecordModel(
        id: '2',
        title: 'أشعة عادية على الصدر - مركز النيل للأشعة',
        category: RecordCategory.imaging,
        fileType: RecordFileType.image,
        date: DateTime(2026, 9, 28),
        sharedWith: 'د. أحمد حسام',
      ),
      MedicalRecordModel(
        id: '3',
        title: 'روشتة علاج السكر - د. أحمد حسام',
        category: RecordCategory.prescriptions,
        fileType: RecordFileType.pdf,
        date: DateTime(2026, 9, 12),
        sharedWith: 'د. أحمد حسام',
      ),
      MedicalRecordModel(
        id: '4',
        title: 'تحليل سكر تراكمي HbA1c - معمل البرج',
        category: RecordCategory.labs,
        fileType: RecordFileType.pdf,
        date: DateTime(2026, 8, 20),
      ),
    ];
