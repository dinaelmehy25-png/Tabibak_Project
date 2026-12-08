import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/clinic_sync_service.dart';
import '../../../../core/services/cloudinary_upload.dart';
import '../../../../core/services/file_picker_service.dart';
import '../../../../core/services/profile_photo_helper.dart';
import '../../../../core/storage/hive_service.dart';
import '../../models/medical_record_model.dart';
import '../../models/published_doctors_model.dart';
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
        // أول تشغيل أو بعد مسح داتا المريض عند تغيّر الحساب: نرجّع مستندات
        // المريض اللي السيرفر بعتها (المزامنة بتكتبها في نفس البوكس) بدل ما
        // نبدأ فاضي.
        records = _recordsFromServer();
        await HiveService.saveMedicalRecords(records);
      } else {
        // تنضيف المستندات التجريبية اللي اتزرعت في النسخ القديمة
        final cleaned = records.where((r) => !_isSeedRecord(r)).toList();
        if (cleaned.length != records.length) {
          records = cleaned;
          await HiveService.saveMedicalRecords(records);
        }
      }
      if (isClosed) return;
      emit(state.copyWith(
          status: MedicalRecordsStatus.loaded, records: records));
      // نشر السجل على Firestore عشان الدكتور يشوفه من شاشة سجلات المرضى.
      pushToFirestore();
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

  /// Doctors shown in the share sheet: the published doctors (Firestore),
  /// otherwise the demo names.
  /// TODO(backend): load the patient's doctors from the API.
  static List<String> get shareDoctors {
    final names = <String>{
      for (final d in PublishedDoctorsModel.docs())
        if ((d['name']?.toString() ?? '').trim().isNotEmpty)
          d['name'].toString().trim(),
    };
    return names.isEmpty
        ? const ['د. أحمد حسام', 'د. سارة منصور']
        : names.toList();
  }

  /// Shares the record with [doctor]. Pass null to stop sharing.
  Future<void> share(String id, String? doctor) async {
    // لو الملف لسه مترفعش (الرفع فشل قبل كده) نحاول تاني قبل المشاركة.
    if (doctor != null) {
      for (final r in state.records) {
        if (r.id == id && r.fileUrl == null && r.filePath != null) {
          final url = await CloudinaryUpload.uploadFile(File(r.filePath!));
          if (url != null) {
            final withUrl = state.records
                .map((x) => x.id == id ? x.copyWith(fileUrl: url) : x)
                .toList();
            emit(state.copyWith(records: withUrl));
            await HiveService.saveMedicalRecords(withUrl);
          }
        }
      }
    }
    final updated = state.records
        .map((r) => r.id == id
            ? r.copyWith(sharedWith: doctor, clearSharedWith: doctor == null)
            : r)
        .toList();
    emit(state.copyWith(records: updated));
    await HiveService.saveMedicalRecords(updated);
    pushToFirestore();
  }

  Future<void> delete(String id) async {
    emit(state.copyWith(
        records: state.records.where((r) => r.id != id).toList()));
    await HiveService.deleteMedicalRecord(id);
    // لو المريض مسح آخر مستند لازم الفاضي يوصل للسيرفر.
    pushToFirestore(skipIfEmpty: false);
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
      final url = await CloudinaryUpload.uploadFile(File(file.path));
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
        fileUrl: url,
      );
      await HiveService.addMedicalRecord(record);
      if (isClosed) return null;
      emit(state
          .copyWith(records: [record, ...state.records], uploading: false));
      pushToFirestore();
      return url == null
          ? 'اتحفظ المستند، بس مارفعش للدكتور (اتأكدي من النت وشاركيه تاني)'
          : 'تم رفع المستند بنجاح ✅';
    } catch (_) {
      if (!isClosed) emit(state.copyWith(uploading: false));
      return 'تعذر رفع الملف';
    }
  }

  /// مستندات المريض زي ما السيرفر بعتها، والمزامنة بتكتبها في نفس البوكس
  /// تحت المفتاح patient_docs_remote:<patientKey>.
  static List _serverDocs() {
    final raw = HiveService.box(HiveService.medicalRecords)
        .get('patient_docs_remote:${ClinicSyncService.patientKey}');
    return raw is List ? raw : const [];
  }

  static List<MedicalRecordModel> _recordsFromServer() => [
        for (final item in _serverDocs())
          if (item is Map)
            MedicalRecordModel.fromMap(Map<String, dynamic>.from(item)),
      ];

  /// نشر سجل المريض (بياناته المختصرة + صورته + مستنداته) على Firestore
  /// عشان الدكتور يشوفه من شاشة سجلات المرضى. فشل الشبكة صامت — النسخة
  /// المحلية في Hive هي الأساس. بتتنادى بعد أي تغيير في المستندات، وكمان
  /// من بروفايل المريض لما الصورة تتغير.
  /// [skipIfEmpty]: الأصل إنه مايبعتش قائمة فاضية — الكتابة merge فالقائمة
  /// الفاضية بتمسح مستندات المريض من عند الدكتور (بيحصل بعد مسح
  /// داتا المريض عند الخروج قبل ما المزامنة ترجّع المستندات).
  /// الاستثناء الوحيد: المريض يمسح آخر مستند — ساعتها لازم نبعت الفاضي.
  static void pushToFirestore({bool skipIfEmpty = true}) {
    unawaited(_pushToFirestore(skipIfEmpty: skipIfEmpty));
  }

  static Future<void> _pushToFirestore({bool skipIfEmpty = true}) async {
    try {
      final localRecords =
          HiveService.getMedicalRecords() ?? const <MedicalRecordModel>[];
      // حماية: منبعتش docs فاضية للسيرفر لو القائمة المحلية فاضية
      // (الكتابة merge فالفاضي بيمسح مستنداته من عند الدكتور).
      if (skipIfEmpty && localRecords.isEmpty) return;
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
      // صورة البروفايل بتتنشر مع البيانات عشان تظهر للدكتور. لو مفيش صورة
      // بنبعت نص فاضي عشان تتشال من عنده.
      final photoBase64 =
          await ProfilePhotoHelper.encodeFile(profile?.photoPath);
      await ClinicSyncService.pushPatientRecord(
        patient: {
          'id': ClinicSyncService.patientKey,
          'name': profile?.fullName ?? '',
          'age': age,
          'gender': '',
          'conditions': profile?.chronicDiseases ?? const <String>[],
          'allergies': const <String>[],
          'photoBase64': photoBase64 ?? '',
        },
        // الدكتور يشوف بس المستندات اللي المريض شاركها (sharedWith)
        docs: [
          for (final r in localRecords)
            if ((r.sharedWith ?? '').trim().isNotEmpty) r.toMap(),
        ],
      );
    } catch (_) {
      // الفشل صامت: أول تغيير جاي هيحاول ينشر تاني
    }
  }
}

/// المستندات التجريبية القديمة (id 1..4 بنفس العناوين): بتتشال من سجل المريض.
bool _isSeedRecord(MedicalRecordModel r) {
  const seeds = {
    '1': 'صورة دم كاملة CBC - معمل المختبر',
    '2': 'أشعة عادية على الصدر - مركز النيل للأشعة',
    '3': 'روشتة علاج السكر - د. أحمد حسام',
    '4': 'تحليل سكر تراكمي HbA1c - معمل البرج',
  };
  return seeds[r.id] == r.title;
}
