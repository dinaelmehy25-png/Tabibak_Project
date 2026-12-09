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
      // ضمّ مستندات الروشتات: أي روشتة على الجهاز وملها مستند في السجل
      // بتتضاف هنا، فالروشتة مش بتضيع لو الـ listener وصل قبل ما القائمة
      // تتكوّن (أول تشغيل أو بعد مسح داتا المريض).
      records = await _withPrescriptionRecords(records);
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

  /// Doctors shown in the share sheet: the published doctors (Firestore).
  /// مفيش دكاترة منشورين = قايمة فاضية، والشاشة بتقول كده.
  /// TODO(backend): load the patient's doctors from the API.
  static List<String> get shareDoctors {
    final names = <String>{
      for (final d in PublishedDoctorsModel.docs())
        if ((d['name']?.toString() ?? '').trim().isNotEmpty)
          d['name'].toString().trim(),
    };
    return names.toList();
  }

  /// Shares the record with [doctor]. Pass null to stop sharing.
  Future<void> share(String id, String? doctor) async {
    // بنعدّل على اللي متخزّن فعلاً (أو اللي على الشاشة لو لسه مفيش تخزين)،
    // مش على نسخة قديمة في الذاكرة — عشان المشاركة ما تمسحش مستندات تانية.
    var base = HiveService.getMedicalRecords() ?? state.records;
    // لو الملف لسه مترفعش (الرفع فشل قبل كده) نحاول تاني قبل المشاركة.
    final target = _recordById(id);
    if (doctor != null &&
        target != null &&
        target.fileUrl == null &&
        target.filePath != null) {
      final url = await CloudinaryUpload.uploadFile(File(target.filePath!));
      if (url != null) {
        base = [
          for (final r in base) r.id == id ? r.copyWith(fileUrl: url) : r
        ];
        await HiveService.saveMedicalRecords(base);
      }
    }
    final updated = [
      for (final r in base)
        r.id == id
            ? r.copyWith(sharedWith: doctor, clearSharedWith: doctor == null)
            : r
    ];
    // لو المستند على الشاشة وملوش صف متخزّن، بنضيفه بدل ما المشاركة تروح هدر.
    if (target != null && !base.any((r) => r.id == id)) {
      updated.insert(
          0,
          target.copyWith(
              sharedWith: doctor, clearSharedWith: doctor == null));
    }
    await HiveService.saveMedicalRecords(updated);
    if (!isClosed) emit(state.copyWith(records: updated));
    pushToFirestore();
  }

  /// المستند من الذاكرة، ولو مش موجود منها من التخزين.
  MedicalRecordModel? _recordById(String id) {
    for (final r in state.records) {
      if (r.id == id) return r;
    }
    for (final r in HiveService.getMedicalRecords() ??
        const <MedicalRecordModel>[]) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> delete(String id) async {
    emit(state.copyWith(
        records: state.records.where((r) => r.id != id).toList()));
    // بنسجّل إن المريض مسحه بإيده، فمستند روشتة ميرجعش تاني بالضمّ.
    await HiveService.markRecordDeleted(id);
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
      // بنضيف على اللي متخزّن فعلاً (ولو لسه مفيش، على نسخة السيرفر) مش
      // على اللي في الذاكرة، عشان مفيش مستند قديم يضيع.
      final existing = HiveService.getMedicalRecords() ?? _recordsFromServer();
      await HiveService.saveMedicalRecords([record, ...existing]);
      if (isClosed) return null;
      emit(state.copyWith(records: [record, ...existing], uploading: false));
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

  /// كل روشتة على الجهاز لازم يكون لها مستند في السجل الطبي. بترجّع القائمة
  /// بعد ما تضيف الناقص، وبتتخطى اللي المريض مسحه بنفسه.
  static Future<List<MedicalRecordModel>> _withPrescriptionRecords(
      List<MedicalRecordModel> records) async {
    try {
      final box = HiveService.box(HiveService.prescriptions);
      final have = {for (final r in records) r.id};
      final deleted = HiveService.getDeletedRecordIds();
      final missing = <String>[];
      for (final key in box.keys) {
        final k = key.toString();
        if (!k.startsWith('rx:')) continue;
        final recordId = 'rx-${k.substring(3)}';
        if (have.contains(recordId) || deleted.contains(recordId)) continue;
        missing.add(k.substring(3));
      }
      if (missing.isEmpty) return records;
      final dates = {for (final id in missing) id: _rxSentAt(box, id)};
      missing.sort((a, b) => dates[b]!.compareTo(dates[a]!));
      final merged = <MedicalRecordModel>[
        for (final id in missing)
          MedicalRecordModel(
            id: 'rx-$id',
            title: 'روشتة من ${_rxDoctor(box, id)}',
            category: RecordCategory.prescriptions,
            fileType: RecordFileType.pdf,
            date: dates[id]!,
          ),
        ...records,
      ];
      await HiveService.saveMedicalRecords(merged);
      return merged;
    } catch (_) {
      return records;
    }
  }

  static Map<String, dynamic>? _rxMap(dynamic box, String id) {
    final raw = box.get('rx:$id');
    return raw is Map ? Map<String, dynamic>.from(raw) : null;
  }

  static String _rxDoctor(dynamic box, String id) =>
      _rxMap(box, id)?['doctorName']?.toString() ?? '';

  static DateTime _rxSentAt(dynamic box, String id) =>
      DateTime.tryParse(_rxMap(box, id)?['sentAt']?.toString() ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0);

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
