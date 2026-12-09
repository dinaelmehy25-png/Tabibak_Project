    import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/queue_ticket_model.dart';
import '../../../../core/services/clinic_sync_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../patient/models/published_doctors_model.dart';
import '../../models/queue_control_model.dart';
import '../../../../core/localization/locale_cubit.dart';

part 'manual_cash_booking_state.dart';

/// مريض من طابور اليوم: (الاسم، الهاتف، السن، ذكر؟). الطابور هو المصدر
/// الحقيقي الوحيد للمرضى في المشروع، وفيه الاسم بس — فالهاتف والسن ونوع
/// المريض بيفضلوا فاضيين والمساعدة بتكتبهم بنفسها.
typedef PatientRecord = (String, String, String, bool?);

/// شاشة الحجز اليدوي (Walk-in): النوع، نوع الحضور، الأولوية، نتائج البحث
/// وحالة «تم الحجز» كلها هنا بدل setState. الحقول النصية والفورم بيفضلوا
/// في الشاشة لأنهم widgets.
class ManualCashBookingCubit extends Cubit<ManualCashBookingState> {
  ManualCashBookingCubit() : super(const ManualCashBookingInitial());

  /// المرضى اللي ممكن البحث فيهم: طابور الدكتور النهارده (اللي جوه، اللي جاي،
  /// اللي مستني، اللي خلص، والغايب) من غير تكرار. مفيش دليل مرضى في المشروع،
  /// والطابور شايل الاسم بس — فالهاتف والسن ونوع المريض بيفضلوا فاضيين.
  static List<PatientRecord> _patientsOf(QueueControlModel? q) {
    if (q == null) return const [];
    final seen = <String>{};
    final out = <PatientRecord>[];
    for (final e in [
      if (q.current != null) q.current!,
      if (q.next != null) q.next!,
      ...q.waiting,
      ...q.done,
      ...q.absent,
    ]) {
      final name = e.patientName.trim();
      if (name.isEmpty || !seen.add(name)) continue;
      out.add((name, '', '', null));
    }
    return out;
  }

  static const List<String> _visitTypes = ['كشف جديد', 'إعادة / استشارة', 'تحاليل'];

  static const int _avgMinutes = 15; // متوسط مدة الكشف

  bool _male = true;
  int _type = 0; // 0 كشف جديد، 1 إعادة، 2 تحاليل
  bool _urgent = false;
  bool _done = false; // true = شاشة «تم الحجز»
  String _query = '';

  // 5:45 م
  static String _fmtTime(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '${h.toString().padLeft(2, '0')}:$m ${t.hour >= 12 ? 'م' : 'ص'}';
  }

  void load() {
    emit(const ManualCashBookingLoading());
    _refresh();
  }

  /// المساعدة مرتبطة بدكتور واحد (من دعوة التسجيل) — الحجز اليدوي بيتسجّل
  /// في طابور دكتورها تلقائيًا، من غير اختيار دكتور في الشاشة.
  static String get _doctorKey {
    final id = HiveService.assistantDoctorId?.trim() ?? '';
    return id.isNotEmpty ? id : 'clinic';
  }

  void _refresh() {
    if (isClosed) return;
    // عادي: في آخر الطابور. طارئ: بعد اللي جوه على طول.
    final queue = QueueControlModel.load(doctorKey: _doctorKey);
    final ticket = queue?.nextNumber ?? 1;
    final inQueue = queue == null ? 0 : queue.waitingCount;
    final ahead = _urgent ? 0 : inQueue + (queue?.current != null ? 1 : 0) - 1; // كام مريض قدامه
    final time = _fmtTime(
        DateTime.now().add(Duration(minutes: _avgMinutes * (ahead + 1))));
    final q = _query.trim();
    final all = _patientsOf(queue);
    final results = q.length >= 2
        ? all.where((p) => p.$1.contains(q)).toList()
        : <PatientRecord>[];
    emit(ManualCashBookingReady(
      male: _male,
      type: _type,
      urgent: _urgent,
      done: _done,
      query: _query,
      results: results,
      ticket: ticket,
      time: time,
    ));
  }

  /// المستخدم بيكتب في خانة البحث.
  void searchChanged(String query) {
    _query = query;
    _refresh();
  }

  /// ملء البيانات من مريض في طابور اليوم (الحقول النصية بتتملي من الشاشة).
  /// بيرجّع رسالة تتعرض للمستخدم.
  String fillFrom(PatientRecord p) {
    if (p.$4 != null) _male = p.$4!;
    _query = '';
    _refresh();
    return LocaleCubit.strings.filledInTheDataOf(p.$1);
  }

  /// آخر مريض في طابور النهارده (زرار «استرجاع آخر بيانات مريض»).
  /// null يعني مفيش حد في الطابور، والزرار بيتقفل.
  PatientRecord? get lastPatient {
    final all = _patientsOf(QueueControlModel.load(doctorKey: _doctorKey));
    return all.isEmpty ? null : all.first;
  }

  void selectGender(bool male) {
    _male = male;
    _refresh();
  }

  void selectType(int type) {
    _type = type;
    _refresh();
  }

  void setUrgent(bool urgent) {
    _urgent = urgent;
    _refresh();
  }

  /// السعة اليومية: عدد الكشف اليومي (maxPatientsPerDay) من دوكيومنت الدكتور
  /// المنشور اللي بينزل من Firestore، وإلا سعة دوكيومنت الطابور زي ما هي.
  /// نفس مصدر assistant_home_cubit بالظبط عشان الرقم اللي بيتعرض هو اللي
  /// بيتفحص بيه — قبل كده الفحص كان على سعة الطابور لوحدها.
  static int _dailyCapacity(int fallback) {
    final docId = HiveService.assistantDoctorId?.trim() ?? '';
    if (docId.isEmpty) return fallback;
    final key = ClinicSyncService.queueDoctorKey(docId);
    for (final d in PublishedDoctorsModel.docs()) {
      if (ClinicSyncService.queueDoctorKey(d['id']?.toString()) == key) {
        final v = (d['maxPatientsPerDay'] as num?)?.toInt() ?? 0;
        if (v > 0) return v;
      }
    }
    return fallback;
  }

  /// سعر الزيارة الحقيقي من بروفايل الدكتور اللي جوه دوكيومنت الدكتور المنشور:
  /// كشف جديد = سعر الكشف، إعادة/استشارة = سعر الإعادة، تحاليل = مفيش مصدر
  /// فبترجع 0. مفيش سعر افتراضي — لو الدكتور ماسجّلش سعره بترجع 0.
  static int _feeFor(int type) {
    if (type == 2) return 0; // التحاليل مش موجودة في بروفايل الدكتور
    final docId = HiveService.assistantDoctorId?.trim() ?? '';
    if (docId.isEmpty) return 0;
    final key = ClinicSyncService.queueDoctorKey(docId);
    for (final d in PublishedDoctorsModel.docs()) {
      if (ClinicSyncService.queueDoctorKey(d['id']?.toString()) == key) {
        final profile = d['profile'];
        if (profile is Map) {
          final field = type == 0 ? 'consultationFee' : 'followUpFee';
          final v = (profile[field] as num?)?.toInt() ?? 0;
          if (v > 0) return v;
        }
        // احتياطي: السعر المنشور العلني (نفس سعر الكشف)
        if (type == 0) return (d['price'] as num?)?.toInt() ?? 0;
        return 0;
      }
    }
    return 0;
  }

  /// السعر المقترح للنوع المختار دلوقتي (بيتعرض في خانة السعر بالشاشة).
  /// 0 = مفيش سعر معروف، فالخانة بتفضل فاضية والمساعدة بتكتبه بنفسها.
  int get suggestedFee => _feeFor(_type);

  /// سعر نوع معيّن من بروفايل الدكتور (بيتعرض تحت اسم النوع في الشاشة).
  /// 0 = مفيش سعر معروف، والشاشة مش بتعرض رقم للنوع ده.
  int feeForType(int type) => _feeFor(type);

  /// تأكيد الحجز (الشاشة بتتأكد من صحة الحقول الأول) ← شاشة «تم الحجز».
  /// [fee] هو اللي في خانة السعر بالشاشة — بيتسجل زي ما هو من غير أي تبديل.
  /// بيرجّع رسالة خطأ لو الحجز مرفوض (عيادة مقفولة / السعة خلصت / مريض مكرر)، وإلا null.
  Future<String?> confirm(String name, int fee) async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q != null) {
      if (!q.clinicOpen) return LocaleCubit.strings.theClinicIsClosedOpen;
      final capacity = _dailyCapacity(q.capacity);
      if (q.entered + q.waitingCount >= capacity) return LocaleCubit.strings.dailyCapacityIsFullPatients(capacity);
      final inQueue = [if (q.current != null) q.current!, if (q.next != null) q.next!, ...q.waiting];
      if (inQueue.any((e) => e.patientName == name)) return LocaleCubit.strings.thisPatientIsAlreadyIn;
      // الحجز اليدوي (كاش) بيتضاف لطابور اليوم؛ الفلوس بتزيد لما يدخل العيادة
      final entry = QueueEntryModel(
        number: q.nextNumber,
        patientName: name,
        state: TicketState.waiting,
        payment: PaymentKind.cash,
        visitType: _visitTypes[_type],
        fee: fee,
      );
      await q.enqueue(entry, urgent: _urgent).save();
    } else {
      // مفيش طابور النهارده: منقولش «تم الحجز» ومفيش تذكرة اتضافت.
      return LocaleCubit.strings.couldNotLoadTodayS2;
    }
    _done = true;
    _refresh();
    return null;
  }

  /// إلغاء وإعادة تعيين / حجز مريض آخر: بيرجّع كل حاجة لأولها.
  void reset() {
    _male = true;
    _type = 0;
    _urgent = false;
    _done = false;
    _query = '';
    _refresh();
  }
}
