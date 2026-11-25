import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/storage/hive_service.dart';
import '../../models/doctor_view_records/medical_document_model.dart';
import '../../models/doctor_view_records/medical_records_demo.dart';
import '../../models/doctor_view_records/patient_brief_model.dart';
part 'doctor_view_records_state.dart';

/// Logic of the patient medical record screen (doctor side).
/// Data lives in the Hive box `HiveService.medicalRecords`:
///   patient:<id> -> Map   docs:<id> -> List<Map>   notes:<id> -> Map<String,String>
class DoctorViewRecordsCubit extends Cubit<DoctorViewRecordsState> {
  DoctorViewRecordsCubit() : super(const DoctorViewRecordsState());

  String _patientId = '';

  Box get _box => HiveService.box(HiveService.medicalRecords);

  String get _patientKey => 'patient:$_patientId';
  String get _docsKey => 'docs:$_patientId';
  String get _notesKey => 'notes:$_patientId';

  // ── Load ────────────────────────────────────────────────────────────────
  Future<void> load(String patientId) async {
    _patientId = patientId;
    emit(state.copyWith(status: RecordsStatus.loading));
    try {
      await _seedIfEmpty();

      final patient = PatientBriefModel.fromMap(
          Map<String, dynamic>.from(_box.get(_patientKey) as Map));

      final docs = ((_box.get(_docsKey) as List?) ?? const [])
          .map((e) =>
              MedicalDocumentModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();

      final rawNotes =
          Map<String, dynamic>.from((_box.get(_notesKey) as Map?) ?? const {});
      final notes = <int, String>{
        for (final e in rawNotes.entries) int.parse(e.key): e.value as String,
      };

      final openId = _firstVisibleId(docs, state.category);

      emit(state.copyWith(
        status: RecordsStatus.loaded,
        patient: patient,
        documents: docs,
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

  Future<void> _seedIfEmpty() async {
    if (_box.containsKey(_patientKey)) return;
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

  /// Saves the doctor's notes to Hive. Shows a message when done.
  Future<void> saveNotes() async {
    try {
      await _box.put(_notesKey, {
        for (final e in state.notes.entries) '${e.key}': e.value,
      });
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

