import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/assistant/models/queue_control_model.dart';
import 'package:tabibak/features/doctor/models/consultation/consultation_model.dart';
import '../../../../core/localization/locale_cubit.dart';


part 'consultation_state.dart';

/// منطق شاشة جلسة الكشف (MedicalSessionScreen).
///
/// الجلسة بتتبني من طابور اليوم الحقيقي (المشترك على Firestore): المريض
/// الحالي هو اللي جوه الكشف في الطابور، و«تأكيد الإنهاء» بينهي دوره ويستدعي
/// التالي في نفس الطابور — فالمساعد والمريض يشوفوا الحركة لحظيًا.
/// لو مفيش حد جوه الكشف (الطابور فاضي) بنرجع لبيانات الديمو كـ placeholder.
class ConsultationCubit extends Cubit<ConsultationState> {
  ConsultationCubit({
    Future<ConsultationModel?> Function()? fetchConsultation,
    DateTime Function()? clock,
  })  : _fetchConsultation = fetchConsultation ?? _fetchFromQueue,
        _now = clock ?? DateTime.now,
        super(const ConsultationState());

  /// طابور الدكتور اللي داخل دلوقتي (uid)، وإلا 'me' زي دوكيومنت النشر —
  /// كل دكتور بيكشف من طابوره هو بس.
  static String get _doctorKey =>
      FirebaseAuth.instance.currentUser?.uid ?? 'me';

  /// الجلسة من طابور اليوم؛ ديمو لو الطابور فاضي أو مفيش حد جوه الكشف.
  static Future<ConsultationModel?> _fetchFromQueue() async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null || q.current == null) return null; // مفيش مريض جوه الكشف
    return ConsultationModel.fromQueue(q);
  }

  final Future<ConsultationModel?> Function() _fetchConsultation;
  final DateTime Function() _now;
  static const _key = 'current';
  Box get _box => HiveService.box(HiveService.consultations);
  Timer? _timer;
  StreamSubscription<BoxEvent>? _queueSub;

  /// رقم التذكرة اللي الطابور دخّلها «جوه الكشف» وقت آخر إنهاء. بتتسجل قبل
  /// حفظ الطابور عشان المراقبة متعتبرهاش مريض جديد يدخل لوحده.
  int? _pulledInNumber;

  /// ابدئي الجلسة: لو فيه جلسة محفوظة في Hive بنكمّل منها (الملاحظات والروشتة
  /// والتايمر)، وإلا بنجيب جلسة جديدة ونحفظها.
  Future<void> load() async {
    emit(const ConsultationState(status: ConsultationStatus.loading));
    try {
      var saved = _readSaved();
      // الجلسة المحفوظة تتستخدم بس لو لسه شغالة وهي نفس المريض اللي جوه الكشف
      // في الطابور. غير كده بنبدأ جلسة جديدة للمريض الحالي.
      if (saved != null) {
        final q = QueueControlModel.load(doctorKey: _doctorKey);
        // هوية المريض في الجلسة = حسابه لو التذكرة جاية من حجز مسجل، وإلا
        // رقم التذكرة المؤقت — نفس اللي ConsultationModel.fromQueue بيحطه.
        final cur = q?.current;
        final currentId = cur == null
            ? null
            : (cur.patientId != null && cur.patientId!.isNotEmpty
                ? cur.patientId!
                : 'q-${cur.number}');
        if (saved.consultation.isFinished ||
            saved.consultation.patient.id != currentId) {
          saved = null;
        }
      }
      final c = saved?.consultation ?? await _fetchConsultation();
      if (c == null) {
        _timer?.cancel();
        emit(const ConsultationState(status: ConsultationStatus.empty));
        _watchQueueForPatient();
        return;
      }
      emit(ConsultationState(
        status: c.isFinished
            ? ConsultationStatus.finished
            : ConsultationStatus.active,
        consultation: c,
        elapsedSeconds: c.durationSeconds(_now()),
        prescriptionDraft: saved?.draft ?? const [],
        isPrescriptionRepeated: saved?.repeated ?? false,
      ));
      if (saved == null) await _persist();
      if (!c.isFinished) _startTimer();
    } catch (e) {
      emit(ConsultationState(
        status: ConsultationStatus.failure,
        errorMessage: LocaleCubit.strings.couldNotLoadTheSession,
      ));
    }
  }

  /// مراقبة الطابور: أول ما المساعد يدخّل مريض الكشف نحمّل جلسته تلقائي.
  ///
  /// بتشتغل في حالتين: الشاشة فاضية (مفيش مريض)، أو الجلسة خلصت ومريض جديد
  /// دخل بعدها. المريض اللي الطابور بيدخّله بنفسه وقت الإنهاء مش «جديد»
  /// (رقمه هو [_pulledInNumber]) فبنسيبه للزر بدل ما الشاشة تنقله غصب عن
  /// الدكتور وهو لسه شايف ملاحظات الجلسة اللي خلصت.
  ///
  /// الاشتراك على البوكس كله مش على مفتاح يوم واحد، وبنقرا مفتاح النهارده
  /// جوه الكولباك — فالمراقبة بتفضل شغالة بعد نص الليل من غير ما تحتاج
  /// إعادة ربط.
  void _watchQueueForPatient() {
    _queueSub?.cancel();
    _queueSub = HiveService.box(HiveService.queue).watch().listen((_) {
      if (isClosed) return;
      final status = state.status;
      if (status != ConsultationStatus.empty &&
          status != ConsultationStatus.finished) {
        return;
      }
      final q = QueueControlModel.load(doctorKey: _doctorKey);
      final c = q?.current;
      if (c == null) return;
      if (status == ConsultationStatus.finished &&
          c.number == _pulledInNumber) {
        return; // التالي اللي الطابور دخّله وقت الإنهاء: الزر بتاعه موجود
      }
      load();
    });
  }

  ({ConsultationModel consultation, List<ConsultationMedicine> draft, bool repeated})?
      _readSaved() {
    try {
      final m = _box.get(_key) as Map?;
      if (m == null) return null;
      return (
        consultation: ConsultationModel.fromMap(m['consultation'] as Map),
        draft: ((m['prescription_draft'] as List?) ?? const [])
            .map((e) => ConsultationMedicine.fromMap(e as Map))
            .toList(),
        repeated: m['is_prescription_repeated'] as bool? ?? false,
      );
    } catch (_) {
      return null; // بيانات تالفة: نتجاهلها ونجيب جلسة جديدة
    }
  }

  /// حفظ الحالة الحالية في Hive.
  Future<void> _persist() async {
    final c = state.consultation;
    if (c == null) return;
    await _box.put(_key, {
      'consultation': c.toMap(),
      'prescription_draft':
          state.prescriptionDraft.map((e) => e.toMap()).toList(),
      'is_prescription_repeated': state.isPrescriptionRepeated,
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final c = state.consultation;
    if (c == null || state.status != ConsultationStatus.active) return;
    emit(state.copyWith(elapsedSeconds: c.durationSeconds(_now())));
  }

  /// حفظ الملاحظات أثناء الكتابة.
  void updateNotes(String notes) {
    final c = state.consultation;
    if (c == null || state.isFinished) return;
    emit(state.copyWith(consultation: c.copyWith(notes: notes)));
    _persist();
  }

  /// "إعادة تكرار الروشتة السابقة": تضيف أدوية آخر روشتة للروشتة الحالية.
  void repeatPreviousPrescription() {
    final prev = state.consultation?.patient.previousPrescription;
    if (prev == null || state.isPrescriptionRepeated || state.isFinished) {
      return;
    }
    final merged = [
      ...state.prescriptionDraft,
      for (final m in prev.medicines)
        if (!state.prescriptionDraft.contains(m)) m,
    ];
    emit(state.copyWith(
      prescriptionDraft: merged,
      isPrescriptionRepeated: true,
      message: LocaleCubit.strings.medicinesAddedToTheCurrent,
    ));
    _persist();
  }

  /// إضافة دواء واحد للروشتة الحالية (لما تيجي من شاشة الروشتة).
  void addMedicine(ConsultationMedicine medicine) {
    if (state.isFinished || state.prescriptionDraft.contains(medicine)) return;
    emit(state.copyWith(
        prescriptionDraft: [...state.prescriptionDraft, medicine]));
    _persist();
  }

  void removeMedicine(ConsultationMedicine medicine) {
    emit(state.copyWith(
      prescriptionDraft:
          state.prescriptionDraft.where((m) => m != medicine).toList(),
    ));
    _persist();
  }

  /// رسالة Toast عامة (مثلاً أزرار "فتح السجل الطبي").
  void notify(String message) => emit(state.copyWith(message: message));

  /// "تأكيد الإنهاء": يوقف التايمر ويثبّت المدة ويحفظ وقت النهاية، ويحرّك
  /// الطابور المشترك: الحالي «تم» والتالي يدخل الكشف (المساعد والمريض
  /// يتحدثوا لحظيًا). فشل تحريك الطابور لا يمنع إنهاء الجلسة محليًا.
  ///
  /// كمان بيحفظ نتيجة الجلسة (ملاحظات الزيارة + أدوية الروشتة + المدة)
  /// على Firestore في clinics/main/consultations عشان تفضل مسجلة وتتوصل
  /// لأي جهاز. فشل الحفظ البعيد صامت — النتيجة متسجلة محليًا برضه.
  Future<void> finishSession() async {
    final c = state.consultation;
    if (c == null || state.isFinished) return;
    _timer?.cancel();
    final ended = c.copyWith(endedAt: _now());
    emit(state.copyWith(
      status: ConsultationStatus.finished,
      consultation: ended,
      elapsedSeconds: ended.durationSeconds(),
    ));
    _persist();

    // تسجيل نتيجة الجلسة (محليًا + على Firestore).
    final outcome = <String, dynamic>{
      'id': 'c-${_now().millisecondsSinceEpoch}',
      'doctorId': FirebaseAuth.instance.currentUser?.uid ?? 'me',
      // حساب المريض (uid) لو التذكرة من حجز مسجل: النتيجة بتتقفل عليه.
      // الأرقام المؤقتة ('q-..') والديمو مش حسابات، فمبتوصلش حد.
      if (!c.patient.id.startsWith('q-') &&
          !c.patient.id.startsWith('demo') &&
          !c.patient.id.startsWith('p-'))
        'patientId': c.patient.id,
      'patientName': ended.patient.name,
      'startedAt': ended.startedAt.toIso8601String(),
      'endedAt': ended.endedAt?.toIso8601String(),
      'durationSeconds': ended.durationSeconds(),
      'notes': ended.notes,
      'medicines': [for (final m in state.prescriptionDraft) m.toMap()],
    };
    try {
      await _box.put('outcome:${outcome['id']}', outcome);
    } catch (_) {
      // التخزين المحلي فشل: النتيجة لسه هتتبعت للسيرفر تحت
    }
    unawaited(ClinicSyncService.pushConsultation(outcome));

    try {
      final q = QueueControlModel.load(doctorKey: _doctorKey);
      if (q != null && q.current != null) {
        // «التالي» هو اللي هيبقى جوه الكشف بعد الإنهاء — بنسجله قبل الحفظ.
        _pulledInNumber = q.next?.number;
        await q.finishCurrent().enterNext(now: _now()).save();
      }
    } catch (_) {
      // الطابور هيتحدث مع أول حركة من المساعد
    }
    // مراقبة الطابور تفضل شغالة بعد الإنهاء: لو كان فاضي ومريض دخل بعده،
    // جلسته تتحمل لوحدها.
    _watchQueueForPatient();
  }

  /// "عرض الجلسة من جديد": يرجّع الجلسة نشطة ويكمل التايمر من آخر مدة.
  void reopenSession() {
    final c = state.consultation;
    if (c == null || !state.isFinished) return;
    final reopened = c.copyWith(clearEndedAt: true);
    // نحافظ على المدة المسجلة بدل ما نحسبها من الوقت الأصلي.
    final resumed = ConsultationModel(
      id: reopened.id,
      patient: reopened.patient,
      startedAt: _now().subtract(Duration(seconds: state.elapsedSeconds)),
      notes: reopened.notes,
      nextPatient: reopened.nextPatient,
    );
    emit(state.copyWith(
      status: ConsultationStatus.active,
      consultation: resumed,
    ));
    _persist();
    _startTimer();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _queueSub?.cancel();
    return super.close();
  }
}
