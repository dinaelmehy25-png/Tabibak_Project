import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/services/clinic_sync_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../models/doctor_view_records/medical_document_model.dart';
import '../../models/doctor_view_records/medical_records_demo.dart';
import '../../models/doctor_view_records/patient_brief_model.dart';
part 'doctor_view_records_state.dart';

/// Logic of the patient medical record screen (doctor side).
///
/// السجل الحقيقي بقى بييجي من Firestore (دوكيومنت clinics/main/patient_records):
/// المريض بينشر مستنداته من شاشته، وملاحظات الدكتور بتتحفظ في نفس الدوكيومنت.
/// Hive (box `HiveService.medicalRecords`) كاش محلي بيتملى من المزامنة:
///   patient:<id> -> Map (بيانات المريض المختصرة)
///   patient_docs_remote:<id> -> List<Map> (مستندات المريض من Firestore)
///   notes:<id> -> Map<String,String> (ملاحظات الدكتور)
///   notes_remote:<id> -> Map<String,String> (نسخة الملاحظات الجاية من السيرفر)
/// لو مفيش سجل منشور لسه بنرجع لبيانات الديمو زي الأول.
class DoctorViewRecordsCubit extends Cubit<DoctorViewRecordsState> {
  DoctorViewRecordsCubit() : super(const DoctorViewRecordsState());

  String _patientId = '';

  Box get _box => HiveService.box(HiveService.medicalRecords);

  String get _patientKey => 'patient:$_patientId';
  String get _docsKey => 'docs:$_patientId';
  String get _notesKey => 'notes:$_patientId';
  String get _remoteDocsKey => 'patient_docs_remote:$_patientId';
  String get _remoteNotesKey => 'notes_remote:$_patientId';

  /// مريض جاي من الطابور برقم تذكرة مؤقت (q-N) أو من الديمو ← السجل
  /// المشترك القديم 'me'. مريض حسابه معروف (uid من التذكرة) ← سجله هو بس.
  static String _recordId(String patientId) =>
      (patientId == 'demo' || patientId.startsWith('q-')) ? 'me' : patientId;

  // ── Load ────────────────────────────────────────────────────────────────
  Future<void> load(String patientId) async {
    _patientId = _recordId(patientId);
    emit(state.copyWith(status: RecordsStatus.loading));
    try {
      // دايمًا نجيب أحدث نسخة من Firestore قبل القراءة من الكاش، مش بس
      // أول مرة: غير كده أي مستند جديد المريض شاركه مش بيظهر غير لو
      // الـ listener الخلفي حدث الكاش وهو شغال.
      await _fetchRemote();
      await _seedIfEmpty();

      final patient = PatientBriefModel.fromMap(
          Map<String, dynamic>.from(_box.get(_patientKey) as Map));

      // المستندات: اللي المريض نشره على Firestore أولاً، ولو مفيش نرجع
      // للمحلي (الديمو عند أول تشغيل).
      final remoteRaw = (_box.get(_remoteDocsKey) as List?) ?? const [];
      final docs = remoteRaw.isNotEmpty
          ? [
              for (var i = 0; i < remoteRaw.length; i++)
                MedicalDocumentModel.fromPatientRecord(
                    Map<String, dynamic>.from(remoteRaw[i] as Map), i + 1),
            ]
          : ((_box.get(_docsKey) as List?) ?? const [])
              .map((e) => MedicalDocumentModel.fromMap(
                  Map<String, dynamic>.from(e as Map)))
              .toList();

      final rawNotes = Map<String, dynamic>.from(
          (_box.get(_notesKey) as Map?) ??
              (_box.get(_remoteNotesKey) as Map?) ??
              const {});
      final notes = <int, String>{
        for (final e in rawNotes.entries) int.parse(e.key): e.value as String,
      };

      // لو التاب الحالي فاضي وفيه مستندات في تاب تاني (مثلاً مستند جديد
      // نوعه أشعة والتاب الافتراضي تحاليل) نفتح على أول تاب فيه مستندات.
      var category = state.category;
      if (docs.isNotEmpty && docs.every((d) => d.category != category)) {
        category = docs.first.category;
      }

      final openId = _firstVisibleId(docs, category);

      emit(state.copyWith(
        status: RecordsStatus.loaded,
        patient: patient,
        documents: docs,
        category: category,
        notes: notes,
        saved: notes.entries
            .where((e) => e.value.trim().isNotEmpty)
            .map((e) => e.key)
            .toSet(),
        openId: openId,
        clearOpenId: openId == null,
      ));
    } catch (_) {
      _say('تعذّر تحميل السجل الطبي', status: RecordsStatus.failure);
    }
  }

  /// بيجيب أحدث سجل منشور من Firestore ويحدّث كاش Hive. بيتنادى كل مرة
  /// الشاشة بتتفتح فيها (من load)، فأي مستند المريض شاركه بيظهر عند أول
  /// فتح بعد المشاركة حتى لو الـ listener الخلفي ماكانش شغال.
  Future<void> _fetchRemote() async {
    try {
      // سجل المريض ده بالظبط (patient:<uid> أو patient:me للحالات القديمة)
      final remote =
          await ClinicSyncService.fetchPatientRecord(forPatientKey: _patientKey);
      if (remote != null && remote['patient'] is Map) {
        await _box.put(_patientKey,
            Map<String, dynamic>.from(remote['patient'] as Map));
        final docs = remote['docs'];
        if (docs is List) {
          await _box.put(_remoteDocsKey, [
            for (final e in docs)
              if (e is Map) Map<String, dynamic>.from(e),
          ]);
        }
        final notes = remote['notes'];
        if (notes is Map) {
          await _box.put(
              _remoteNotesKey, Map<String, dynamic>.from(notes));
        }
      }
    } catch (_) {
      // مفيش نت أو سجل منشور: نكمل على الكاش الموجود
    }
  }

  Future<void> _seedIfEmpty() async {
    if (_box.containsKey(_patientKey)) return;
    // مفيش سجل منشور ولا كاش: ديمو لأول تشغيل.
    await _box.put(_patientKey, MedicalRecordsDemo.patient(_patientId).toMap());
    await _box.put(
        _docsKey, MedicalRecordsDemo.documents.map((d) => d.toMap()).toList());
    await _box.put(_notesKey, {
      for (final e in MedicalRecordsDemo.notes.entries) '${e.key}': e.value,
    });
  }

  // ── UI actions ──────────────────────────────────────────────────────────
  void selectCategory(DocCategory category) {
    final visible = state.documents.where((d) => d.category == category);
    final keep = visible.any((d) => d.id == state.openId);
    final next = keep ? state.openId : _firstVisibleId(state.documents, category);
    emit(state.copyWith(
      category: category,
      openId: next,
      clearOpenId: next == null,
    ));
  }

  void toggleOpen(int id) {
    final closing = state.openId == id;
    emit(state.copyWith(openId: closing ? null : id, clearOpenId: closing));
  }

  void openViewer(MedicalDocumentModel doc) =>
      emit(state.copyWith(viewer: doc));

  void closeViewer() => emit(state.copyWith(clearViewer: true));

  void updateNote(int id, String text) {
    emit(state.copyWith(notes: {...state.notes, id: text}));
  }

  /// Saves the doctor's notes to Hive and pushes them to the shared record
  /// on Firestore (merge, فبيانات المريض نفسها متتأثرش).
  Future<void> saveNotes() async {
    try {
      final map = {
        for (final e in state.notes.entries) '${e.key}': e.value,
      };
      await _box.put(_notesKey, map);
      unawaited(ClinicSyncService.pushPatientRecordNotes(map,
          forPatientKey: _patientKey));
      emit(state.copyWith(
        saved: state.notes.entries
            .where((e) => e.value.trim().isNotEmpty)
            .map((e) => e.key)
            .toSet(),
      ));
      _say('تم حفظ الملاحظات');
    } catch (_) {
      _say('تعذّر حفظ الملاحظات');
    }
  }

  // ── helpers ─────────────────────────────────────────────────────────────
  int? _firstVisibleId(List<MedicalDocumentModel> docs, DocCategory category) {
    for (final d in docs) {
      if (d.category == category) return d.id;
    }
    return null;
  }

  /// One-shot message for a SnackBar (messageId makes equal texts fire again).
  void _say(String text, {RecordsStatus? status}) {
    emit(state.copyWith(
      status: status,
      message: text,
      messageId: state.messageId + 1,
    ));
  }
}

