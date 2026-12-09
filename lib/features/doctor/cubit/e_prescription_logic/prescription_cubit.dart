import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/features/doctor/models/doctor_view_records/patient_brief_model.dart';
import 'package:tabibak/features/doctor/models/e_prescription/prescription_model.dart';
import 'package:tabibak/features/doctor/models/edit_doctor_profile/doctor_profile_model.dart';
import 'package:tabibak/features/notifications/cubit/notifications_cubit.dart';
import 'package:tabibak/features/notifications/models/notification_model.dart';

import '../../../../core/storage/hive_service.dart';
import '../../../../core/localization/locale_cubit.dart';


part 'prescription_state.dart';

/// Logic of the electronic prescription screen.
///
/// Hive (box `HiveService.prescriptions`):
///   draft:<doctorId>:<patientId>  the prescription being written. It is saved
///                                  after EVERY change, so leaving the screen loses nothing.
///   rx:<id>                        a saved prescription (after "حفظ وإرسال").
///   index:<patientId>              ids of the patient's prescriptions, newest first.
class PrescriptionCubit extends Cubit<PrescriptionState> {
  PrescriptionCubit() : super(const PrescriptionState());

  String _doctorId = 'me';
  String _patientId = '';

  /// اسم/عمر المريض الجايين من شاشة الكشف (احتياطي لو مفيش سجل طبي مخزّن).
  String? _patientName;
  int? _patientAge;

  Box get _box => HiveService.box(HiveService.prescriptions);
  String get _draftKey => 'draft:$_doctorId:$_patientId';
  static String _rxKey(String id) => 'rx:$id';

  /// علم التنضيفة الواحدة بتاعة روشتات الديمو القديمة.
  static const String _demoCleanupKey = 'demo_cleanup_v1';
  static String _indexKey(String patientId) => 'index:$patientId';

  // ── Static helper (for the patient's records / history screens) ─────────
  /// Saved prescriptions of a patient, newest first.
  static List<PrescriptionModel> sentFor(String patientId) {
    final box = HiveService.box(HiveService.prescriptions);
    final ids = (box.get(_indexKey(patientId)) as List?) ?? const [];
    final result = <PrescriptionModel>[];
    for (final id in ids) {
      final raw = box.get(_rxKey(id as String));
      if (raw is Map) {
        result.add(PrescriptionModel.fromMap(Map<String, dynamic>.from(raw)));
      }
    }
    return result;
  }

  // ── Load ────────────────────────────────────────────────────────────────
  Future<void> load({
    required String patientId,
    String doctorId = 'me',
    String? diagnosis,
    String? patientName,
    int? patientAge,
  }) async {
    _patientName = patientName;
    _patientAge = patientAge;
    // المريض بيوصل بصيغتين: uid خام (من شاشة الجلسة) أو 'patient:<uid>' (من
    // سجل المريض المنشور، اللي بيحط 'id' = patientKey). بنطبّعهم لـ uid خام
    // واحد عشان نفس المريض يقرا نفس السجل ونفس المسودة، والتذكرة والروشتة
    // تتقفلوا على حسابه الصح.
    final pid = patientId.startsWith('patient:')
        ? patientId.substring('patient:'.length)
        : patientId;
    _patientId = pid;
    // 'me' (الافتراضي القديم) بقت تعني uid بتاع الدكتور المسجل دخوله.
    _doctorId = doctorId == 'me'
        ? (FirebaseAuth.instance.currentUser?.uid ?? 'me')
        : doctorId;
    emit(state.copyWith(status: PrescriptionLoadStatus.loading));
    await _purgeDemoPrescriptionsOnce();
    try {
      final raw = _box.get(_draftKey);
      PrescriptionModel rx;
      if (raw is Map) {
        // المسودة بتتحفظ بهوية الدكتور وقت إنشائها، فلو البروفايل اتغير —
        // أو كانت متخزنة بالمفتاح القديم 'me' — الاسم والتخصص بيفضلوا قديمين.
        // بنحدّثهم من البروفايل الحالي كل مرة، ومعاهم الـ id بتاع الدكتور.
        final doctor = _readDoctor(_doctorId);
        rx = PrescriptionModel.fromMap(Map<String, dynamic>.from(raw)).copyWith(
          doctorId: _doctorId,
          doctorName: doctor.name,
          doctorTitle: doctor.specialty,
        );
      } else {
        final patient = _readPatient(pid);
        final doctor = _readDoctor(_doctorId);
        // كل روشتة جديدة بتبدأ فاضية (مفيش أدوية ولا تشخيص من الديمو).
        // التشخيص بس هو اللي بيتاخد من الجلسة لو اتبعت.
        rx = PrescriptionModel.empty(
          patientId: pid,
          patientName: patient.name,
          patientAge: patient.age,
          doctorId: _doctorId,
          doctorName: doctor.name,
          doctorTitle: doctor.specialty,
          diagnosis: diagnosis ?? '',
        );
        await _box.put(_draftKey, rx.toMap());
      }
      emit(state.copyWith(
          status: PrescriptionLoadStatus.ready, prescription: rx));
    } catch (_) {
      _say(LocaleCubit.strings.couldNotLoadThePrescription, status: PrescriptionLoadStatus.failure);
    }
  }

  // ── One-time demo cleanup ───────────────────────────────────────────────
  /// مرة واحدة بس على الجهاز: بتمسح أي روشتة من أيام الديمو كانت متخزنة
  /// (مسودة أو مرسلة) قبل ما الديمو يتشال، عشان الشاشة تفتح على روشتة فاضية.
  /// اللي بيتشال بس هو اللي بيطابق بصمة الديمو القديمة كلها مع بعض.
  Future<void> _purgeDemoPrescriptionsOnce() async {
    try {
      if (_box.get(_demoCleanupKey) == true) return;
      for (final key in _box.keys.toList()) {
        if (key is! String) continue;
        if (!key.startsWith('draft:') && !key.startsWith('rx:')) continue;
        final raw = _box.get(key);
        if (raw is! Map) continue;
        PrescriptionModel rx;
        try {
          rx = PrescriptionModel.fromMap(Map<String, dynamic>.from(raw));
        } catch (_) {
          continue;
        }
        if (!_isDemoPrescription(rx)) continue;
        await _box.delete(key);
        if (key.startsWith('rx:')) {
          // المرسلة بتتشال من فهرس المريض كمان
          final ids = List<String>.from(
              (_box.get(_indexKey(rx.patientId)) as List?) ?? const []);
          if (ids.remove(rx.id)) {
            await _box.put(_indexKey(rx.patientId), ids);
          }
        }
      }
      // العلم بيتحط بعد المسح: لو حصل خطأ بيتعاد في الفتحة الجاية.
      await _box.put(_demoCleanupKey, true);
    } catch (_) {
      // فشل صامت: تنضيفة قديمة مش هتوقف شاشة الروشتة.
    }
  }

  /// بصمة روشتة الديمو القديمة (كانت PrescriptionDemo.draft): التشخيص،
  /// النصيحة، واسمين الدوا بالجرعة بالظبط — لازم تتطابق كلها مع بعض.
  /// أي روشتة حقيقية بتختلف في واحدة منها، فبتفضل مكانها.
  static bool _isDemoPrescription(PrescriptionModel rx) {
    if (rx.diagnosis.trim() != 'التهاب حاد بالحلق وشعب هوائية') return false;
    if (rx.advice.trim() != 'الراحة التامة لمدة 3 أيام مع تجنب المشروبات الباردة') {
      return false;
    }
    final names = rx.medicines.map((m) => m.name.trim()).toSet();
    return names.contains('أوجمنتين 1 جرام - Augmentin 1g Tablets') &&
        names.contains('ميوكوسولفان 30 مجم - Mucosolvan 30mg Tablets');
  }

  // The patient comes from the medical-records feature, the doctor from the
  // profile feature (same Hive data the other screens use).
  PatientBriefModel _readPatient(String id) {
    try {
      final raw = HiveService.box(HiveService.medicalRecords).get('patient:$id');
      if (raw is Map) {
        return PatientBriefModel.fromMap(Map<String, dynamic>.from(raw));
      }
    } catch (_) {}
    // مفيش سجل مخزّن للمريض: بنستخدم اللي جاي من الكشف، وإلا بيانات فاضية —
    // ممنوع نعرض اسم مريض وهمي.
    return PatientBriefModel(
      id: id,
      name: (_patientName ?? '').trim(),
      age: _patientAge ?? 0,
      gender: '',
    );
  }

  /// البروفايل لو موجود فعلًا (null لو مفيش لا بمفتاح الـ uid ولا القديم).
  /// البروفايل بيتخزن بمفتاح الـ uid ('profile:<uid>')، والمفتاح القديم 'me'
  /// بنقراه كمان عشان اسم الدكتور مايقعش على الديمو.
  DoctorProfileModel? _tryReadDoctor(String id) {
    final box = HiveService.box(HiveService.doctors);
    for (final key in ['profile:$id', 'profile:me']) {
      try {
        final raw = box.get(key);
        if (raw is Map) {
          return DoctorProfileModel.fromMap(Map<String, dynamic>.from(raw));
        }
      } catch (_) {}
    }
    return null;
  }

  DoctorProfileModel _readDoctor(String id) =>
      _tryReadDoctor(id) ?? _emptyDoctor(id);

  /// بروفايل فاضي للدكتور اللي لسه مكمّلش بروفايله (من غير أي بيانات وهمية).
  static DoctorProfileModel _emptyDoctor(String id) => DoctorProfileModel(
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

  // ── Editing (only while it is a draft) ──────────────────────────────────
  void _edit(PrescriptionModel Function(PrescriptionModel rx) update) {
    final rx = state.prescription;
    if (rx == null || rx.isSent) return;
    final next = update(rx);
    emit(state.copyWith(prescription: next));
    unawaited(_box.put(_draftKey, next.toMap())); // auto-save the draft
  }

  void editMedicine(
      int id, MedicineItemModel Function(MedicineItemModel m) update) {
    _edit((rx) => rx.copyWith(medicines: [
          for (final m in rx.medicines) m.id == id ? update(m) : m,
        ]));
  }

  void addMedicine() => _edit((rx) => rx.copyWith(
        medicines: [
          ...rx.medicines,
          MedicineItemModel(
            id: rx.nextMedicineId,
            name: '',
            frequency: PrescriptionOptions.frequencies[1],
            days: 5,
            meal: PrescriptionOptions.meals[0],
          ),
        ],
        nextMedicineId: rx.nextMedicineId + 1,
      ));

  void removeMedicine(int id) => _edit((rx) =>
      rx.copyWith(medicines: rx.medicines.where((m) => m.id != id).toList()));

  void setTest(String label, bool selected) => _edit((rx) => rx.copyWith(
        tests: [
          for (final t in rx.tests)
            t.label == label ? t.copyWith(selected: selected) : t,
        ],
      ));

  /// A custom test typed by the doctor (selected right away).
  void addTest(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final label = '🧪 $clean';
    _edit((rx) {
      final exists =
          rx.tests.any((t) => t.label.toLowerCase() == label.toLowerCase());
      return rx.copyWith(
        tests: exists
            ? [
                for (final t in rx.tests)
                  t.label.toLowerCase() == label.toLowerCase()
                      ? t.copyWith(selected: true)
                      : t,
              ]
            : [...rx.tests, TestOrderModel(label, selected: true)],
      );
    });
  }

  void setAdvice(String text) => _edit((rx) => rx.copyWith(advice: text));

  // ── Send / re-open ──────────────────────────────────────────────────────
  /// يحفظ الروشتة (سطور الأدوية الفاضية بتتشال) ويبعتها للمريض:
  /// بتتكتب على Firestore (بتظهر في سجله الطبي) وبييجيله إشعار بيها.
  /// فشل الإرسال صامت — النسخة المحلية محفوظة والمزامنة بتتعاد.
  Future<void> send() async {
    final rx = state.prescription;
    if (rx == null || rx.isSent) return;
    if (!rx.canSend) {
      _say(LocaleCubit.strings.addAtLeastOneMedicine);
      return;
    }
    // ختم الهوية قبل الإرسال: الـ uid الحقيقي (قاعدة السيرفر بتقارن
    // doctorId بالـ uid، والمسودات القديمة متخزنة بـ 'me')، ومعاه الاسم
    // والتخصص من البروفايل الحالي عشان مايتبعتش اسم قديم للمريض.
    final doctor = _tryReadDoctor(_doctorId);
    final sent = rx.copyWith(
      medicines: rx.namedMedicines,
      status: PrescriptionStatus.sent,
      sentAt: DateTime.now(),
      doctorId: _doctorId,
      doctorName: doctor?.name,
      doctorTitle: doctor?.specialty,
    );
    try {
      await _box.put(_rxKey(sent.id), sent.toMap());
      final ids = List<String>.from(
          (_box.get(_indexKey(sent.patientId)) as List?) ?? const []);
      ids
        ..remove(sent.id)
        ..insert(0, sent.id);
      await _box.put(_indexKey(sent.patientId), ids);
      await _box.delete(_draftKey);
      emit(state.copyWith(prescription: sent));

      // الإرسال الفعلي للمريض (Firestore + إشعار).
      unawaited(ClinicSyncService.pushPrescription(sent.toMap()));
      final medicines = sent.namedMedicines.map((m) => m.name).join('، ');
      // الإشعار بيتقفل على حساب المريض صاحب الروشتة (uid)، مش قناة مشتركة.
      unawaited(NotificationsCubit.addTo(
        'patient:${sent.patientId}',
        NotificationModel(
          id: 'rx-${sent.id}',
          kind: NotificationKind.prescription,
          title: 'روشتة جديدة من ${sent.doctorName}',
          body: medicines.isEmpty
              ? 'تم إرسال روشتة جديدة لك.'
              : 'الأدوية: $medicines',
          createdAt: DateTime.now(),
          data: {'prescriptionId': sent.id},
        ),
      ));

      _say(LocaleCubit.strings.prescriptionSavedAndSentTo(sent.patientName));
    } catch (_) {
      _say(LocaleCubit.strings.couldNotSaveThePrescription);
    }
  }

  /// "تعديل": back to a draft (sending again overwrites the same prescription).
  void reopen() {
    final rx = state.prescription;
    if (rx == null || !rx.isSent) return;
    final draft =
        rx.copyWith(status: PrescriptionStatus.draft, clearSentAt: true);
    emit(state.copyWith(prescription: draft));
    unawaited(_box.put(_draftKey, draft.toMap()));
  }

  void _say(String text, {PrescriptionLoadStatus? status}) {
    emit(state.copyWith(
        status: status, message: text, messageId: state.messageId + 1));
  }
}
