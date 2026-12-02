 import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/storage/hive_service.dart';
import '../../models/queue_control_model.dart';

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

  Future<void> load() async {
    emit(const AssistantQueueLoading());
    try {
      // طابور فاضي لليوم لو لسه مفيش (بيتزامن مع Firestore من save)
      if (QueueControlModel.load(doctorKey: _doctorKey) == null) {
        await QueueControlModel.emptyToday(doctorKey: _doctorKey).save();
      }
      _refresh();
      _queueSub ??= HiveService.box(HiveService.queue).watch().listen((_) => _refresh());
      // عداد الوقت المستغرق مع المريض الحالي: بيحدّث «دلوقتي» كل ثانية
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    } catch (_) {
      emit(const AssistantQueueFailure('تعذر تحميل الطابور'));
    }
  }

  void _refresh() {
    final queue = QueueControlModel.load(doctorKey: _doctorKey);
    if (isClosed || queue == null) return;
    emit(AssistantQueueLoaded(
      queue: queue,
      tab: _tab,
      absentAlert: _absentAlert,
      now: DateTime.now(),
    ));
  }

  /// بيشتغل كل ثانية: مفيش داعي لإعادة بناء الشاشة غير وفيه مريض جوه.
  void _tick() {
    final s = state;
    if (isClosed || s is! AssistantQueueLoaded || s.queue.current == null) return;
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
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return 'تعذر تحميل الطابور';
    if (q.current != null) return 'أنهِ الكشف الحالي أولاً';
    if (!q.clinicOpen) return 'العيادة مغلقة';
    final n = q.next;
    if (n == null) return 'لا يوجد مرضى بالانتظار';
    await q.enterNext().save(); // الـ watch بيحدّث الشاشة
    return 'دخل المريض #${n.number} إلى العيادة';
  }

  /// المريض الحالي خلّص كشفه.
  Future<String> finishCurrent() async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return 'تعذر تحميل الطابور';
    if (q.current == null) return 'لا يوجد مريض بالداخل';
    await q.finishCurrent().save();
    return 'تم الكشف والخروج — جاهز لإدخال المريض التالي';
  }

  /// المريض الحالي يرجع أول الانتظار.
  Future<String> pauseCurrent() async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return 'تعذر تحميل الطابور';
    final c = q.current;
    if (c == null) return 'لا يوجد مريض بالداخل';
    await q.pauseCurrent().save();
    return 'أُعيد ${c.patientName} إلى الطابور';
  }

  /// التالي غائب: بينقله لقايمة الغائبين ويفعّل تنبيه الشاغر.
  Future<void> markNextAbsent() async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    final n = q?.next;
    if (q == null || n == null) return;
    _absentAlert = n.number.toString().padLeft(2, '0');
    await q.markNextAbsent().save();
  }

  /// تقديم/تأخير مريض في الانتظار (delta: -1 لفوق، +1 لتحت).
  Future<void> moveWaiting(int index, int delta) async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null) return;
    await q.move(index, delta).save();
  }

  /// مريض من الانتظار يتسجل غائب.
  Future<String> markWaitingAbsent(int index) async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q == null || index < 0 || index >= q.waiting.length) return 'تعذر تحميل الطابور';
    await q.markAbsent(index).save();
    return 'سُجّل كغائب';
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
