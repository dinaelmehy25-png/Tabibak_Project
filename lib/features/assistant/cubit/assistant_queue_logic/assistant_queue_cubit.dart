   import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/storage/hive_service.dart';
import '../../models/queue_control_model.dart';
import '../../../../core/localization/locale_cubit.dart';

part 'assistant_queue_state.dart';

/// شاشة إدارة الطابور التفاعلي: كل حالة الطابور (الحالي، التالي، الانتظار،
/// تم الكشف، الغائبين، التاب المختار، تنبيه الشاغر) هنا بدل setState.
/// بتقرا من Hive وبتسمع على تغييراته، فأي تعديل من شاشة تانية يظهر هنا لحظياً.
/// لما الـ API يتوصل، بنبدّل Hive بـ Dio هنا بس.
class AssistantQueueCubit extends Cubit<AssistantQueueState> {
  AssistantQueueCubit() : super(const AssistantQueueInitial());

  StreamSubscription<dynamic>? _queueSub;
  Timer? _ticker;

  int _tab = 0; // 0 انتظار، 1 تم الكشف، 2 غائب

  /// رقم آخر مريض اتسجّل غائب (بصيغة «09»). لو مش null بيظهر تنبيه الشاغر.
  /// رقم آخر مريض اتسجّل غائب (بصيغة «09»). لو مش null بيظهر تنبيه الشاغر.
  String? _absentAlert;

  /// المساعدة مرتبطة بدكتور واحد (من دعوة التسجيل) — طابورها هو طابوره.
  /// مفيش ربط (حساب قديم) ← الطابور المشترك 'clinic' زي زمان.
  static String get _doctorKey {
    final id = HiveService.assistantDoctorId?.trim() ?? '';
    return id.isNotEmpty ? id : 'clinic';
  }

  // ───────────── محوّل الأيام ─────────────

  /// اليوم المختار في محوّل الأيام (ISO yyyy-MM-dd). الافتراضي: النهارده.
  String _dateIso = QueueControlModel.todayIso();

  /// تاريخ النهارده اللي الكيوبت متظبط عليه. بيتحدث لوحده عند منتصف الليل
  /// عشان الشاشة المفتوحة تنتقل لليوم الجديد من غير ما تتقفل وتتفتح.
  String _armedToday = QueueControlModel.todayIso();

  String get selectedDateIso => _dateIso;

  /// المحوّل على النهارده؟ إجراءات الطابور (دخول/إنهاء/غياب/ترتيب) متاحة
  /// يوم الكشف الفعلي بس؛ الأيام الجاية عرض بس.
  bool get isTodaySelected => _dateIso == QueueControlModel.todayIso();

  /// الأيام السبعة في المحوّل: (iso التاريخ، اسم اليوم للعرض، «يوم/شهر»).
  static List<(String, String, String)> get days {
    final now = DateTime.now();
    return [
      for (var i = 0; i < 7; i++)
        () {
          final d = now.add(Duration(days: i));
          final label = i == 0
              ? 'اليوم'
              : i == 1
                  ? 'بكرة'
                  : DateFormat('EEEE', 'ar').format(d);
          return (
            d.toIso8601String().substring(0, 10),
            label,
            '${d.day}/${d.month}',
          );
        }(),
    ];
  }

  /// تبديل اليوم المعروض. مفيش كتابة هنا: اليوم الفاضي بيتعرض من
  /// الذاكرة بس (عشان منعملش دوكيومنت فاضي في Firestore ليوم لسه ماجاش).
  void selectDate(String dateIso) {
    if (dateIso == _dateIso) return;
    _dateIso = dateIso;
    _absentAlert = null;
    _tab = 0;
    _refresh();
  }

  /// المحوّل على يوم جاي ← عرض بس، الأكشنز بتتجاهل.
  bool get _viewOnly => !isTodaySelected;

  Future<void> load() async {
    emit(const AssistantQueueLoading());
    try {
      // طابور فاضي للنهارده لو لسه مفيش (بيتزامن مع Firestore من save).
      // الأيام الجاية عرض بس: مبنكتبش دوكيومنت فاضي ليوم لسه ماجاش.
      if (QueueControlModel.load(doctorKey: _doctorKey) == null) {
        await QueueControlModel.emptyToday(doctorKey: _doctorKey).save();
      }
      // ترقية لمرة واحدة: الطابور اللي اتكوّن قبل ترتيب الوقت بيتعاد ترقيمه
      // بترتيب وقت الموعد (اللي خلّص والغايب أرقامهم ثابتة). لو مفيش تذكرة
      // عليها وقت، مفيش تغيير خالص.
      final loaded = QueueControlModel.load(doctorKey: _doctorKey);
      if (loaded != null) {
        final active = <QueueEntryModel>[
          if (loaded.next != null) loaded.next!,
          ...loaded.waiting,
        ];
        if (active.any((e) => e.appointmentMinutes != null)) {
          final fixed = loaded.renumber();
          if (fixed != loaded) await fixed.save();
        }
      }
      _refresh();
      _queueSub ??= HiveService.box(HiveService.queue).watch().listen((_) => _refresh());
      // عداد الوقت المستغرق مع المريض الحالي: بيحدّث «دلوقتي» كل ثانية
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    } catch (_) {
      emit(AssistantQueueFailure(LocaleCubit.strings.couldNotLoadTheQueue));
    }
  }

  void _refresh() {
    // اليوم المختار مفيهوش طابور لسه ← نعرض يوم فاضي من الذاكرة (من غير
    // save، عشان منكتبش دوكيومنت فاضي ليوم جاي في Firestore).
    final queue = QueueControlModel.load(doctorKey: _doctorKey, dateIso: _dateIso) ??
        QueueControlModel.emptyFor(_dateIso, doctorKey: _doctorKey);
    if (isClosed) return;
    emit(AssistantQueueLoaded(
      queue: queue,
      tab: _tab,
      absentAlert: _absentAlert,
      now: DateTime.now(),
    ));
  }

  /// بيشتغل كل ثانية: بيحدّث عداد الوقت لو فيه مريض جوه، وبيتابع تغيّر اليوم
  /// عشان الشاشة المفتوحة عبر منتصف الليل تنتقل لليوم الجديد لوحدها.
  void _tick() {
    if (isClosed) return;
    _rollOverDayIfNeeded();
    final s = state;
    if (s is! AssistantQueueLoaded || s.queue.current == null) return;
    _refresh();
  }

  /// بداية يوم جديد والشاشة مفتوحة: لو المحوّل كان على «النهارده» بينتقل
  /// لليوم الجديد، ولو كان على يوم تاني بيفضل زي ما هو.
  void _rollOverDayIfNeeded() {
    final today = QueueControlModel.todayIso();
    if (today == _armedToday) return;
    final wasOnToday = _dateIso == _armedToday;
    _armedToday = today;
    if (!wasOnToday) return;
    _dateIso = today;
    _absentAlert = null;
    _refresh();
  }

  /// تغيير التاب المختار.
  void selectTab(int tab) {
    _tab = tab;
    _refresh();
  }

  // ───────────── إجراءات الطابور (بترجّع رسالة تتعرض للمستخدم) ─────────────

  /// التالي يدخل العيادة.
  Future<String> enterNext() async {
    if (_viewOnly) return LocaleCubit.strings.theLiveQueueOnlyWorks;
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return LocaleCubit.strings.couldNotLoadTheQueue;
    if (q.current != null) return LocaleCubit.strings.finishTheCurrentVisitFirst;
    if (!q.clinicOpen) return LocaleCubit.strings.theClinicIsClosed;
    final n = q.next;
    if (n == null) return LocaleCubit.strings.noPatientsWaiting;
    await q.enterNext().save(); // الـ watch بيحدّث الشاشة
    return LocaleCubit.strings.patientEnteredTheClinic(n.number);
  }

  /// المريض الحالي خلّص كشفه.
  Future<String> finishCurrent() async {
    if (_viewOnly) return LocaleCubit.strings.theLiveQueueOnlyWorks;
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return LocaleCubit.strings.couldNotLoadTheQueue;
    if (q.current == null) return LocaleCubit.strings.noPatientInside;
    await q.finishCurrent().save();
    return LocaleCubit.strings.visitDoneAndPatientLeft;
  }

  /// المريض الحالي يرجع أول الانتظار.
  Future<String> pauseCurrent() async {
    if (_viewOnly) return LocaleCubit.strings.theLiveQueueOnlyWorks;
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return LocaleCubit.strings.couldNotLoadTheQueue;
    final c = q.current;
    if (c == null) return LocaleCubit.strings.noPatientInside;
    await q.pauseCurrent().save();
    return LocaleCubit.strings.wasReturnedToTheQueue(c.patientName);
  }

  /// المريض التالي يرجع لأول قايمة الانتظار قبل ما يدخل العيادة، واللي
  /// بعده هو اللي يبقى «التالي». رقمه بيفضل بترتيب وقته.
  Future<String> returnNextToWaiting() async {
    if (_viewOnly) return LocaleCubit.strings.theLiveQueueOnlyWorks;
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    final n = q?.next;
    if (q == null || n == null) return LocaleCubit.strings.noNextPatient;
    if (q.waiting.isEmpty) {
      return LocaleCubit.strings.noOtherPatientIsWaiting;
    }
    await q.returnNextToWaiting().save();
    return LocaleCubit.strings.wasMovedToTheFront(n.patientName);
  }

  /// التالي غائب: بينقله لقايمة الغائبين ويفعّل تنبيه الشاغر.
  Future<void> markNextAbsent() async {
    if (_viewOnly) return;
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    final n = q?.next;
    if (q == null || n == null) return;
    _absentAlert = n.number.toString().padLeft(2, '0');
    await q.markNextAbsent().save();
  }

  /// تقديم/تأخير مريض في الانتظار (delta: -1 لفوق، +1 لتحت).
  Future<void> moveWaiting(int index, int delta) async {
    if (_viewOnly) return;
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return;
    await q.move(index, delta).save();
  }

  /// مريض من الانتظار يتسجل غائب.
  Future<String> markWaitingAbsent(int index) async {
    if (_viewOnly) return LocaleCubit.strings.theLiveQueueOnlyWorks;
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null || index < 0 || index >= q.waiting.length) return LocaleCubit.strings.couldNotLoadTheQueue;
    await q.markAbsent(index).save();
    return LocaleCubit.strings.markedAsAbsent;
  }

  /// إخفاء تنبيه الشاغر (إرسال الإشعار أو تجاهله - الاتنين بيقفلوه).
  void dismissAbsentAlert() {
    _absentAlert = null;
    _refresh();
  }

  @override
  Future<void> close() {
    _queueSub?.cancel();
    _ticker?.cancel();
    return super.close();
  }
}
