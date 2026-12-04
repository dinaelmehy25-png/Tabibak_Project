   import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/queue_ticket_model.dart';
import '../../../../core/storage/hive_service.dart';
import '../../models/queue_control_model.dart';

part 'manual_cash_booking_state.dart';

/// مريض مسجل في الدليل التجريبي: (الاسم، الهاتف، السن، ذكر؟).
typedef PatientRecord = (String, String, String, bool);

/// شاشة الحجز اليدوي (Walk-in): النوع، نوع الحضور، الأولوية، نتائج البحث
/// وحالة «تم الحجز» كلها هنا بدل setState. الحقول النصية والفورم بيفضلوا
/// في الشاشة لأنهم widgets. لما الـ API يتوصل، بنبدّل الدليل والأرقام
/// التجريبية بـ Dio هنا بس.
class ManualCashBookingCubit extends Cubit<ManualCashBookingState> {
  ManualCashBookingCubit() : super(const ManualCashBookingInitial());

  // مرضى تجريبيين للبحث
  static const List<PatientRecord> patients = [
    ('محمد إبراهيم سعيد', '1012345678', '38', true),
    ('فاطمة أحمد علي', '1112223334', '29', false),
    ('خالد محمود حسن', '1223344556', '54', true),
  ];

  // سعر الكشف حسب النوع: 0 كشف جديد، 1 إعادة، 2 تحاليل (نفس أرقام البيانات التجريبية)
  static const List<int> _fees = [350, 150, 150];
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
    final results = q.length >= 2
        ? patients.where((p) => p.$1.contains(q) || p.$2.contains(q)).toList()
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

  /// ملء البيانات من مريض مسجل (الحقول النصية بتتملي من الشاشة).
  /// بيرجّع رسالة تتعرض للمستخدم.
  String fillFrom(PatientRecord p) {
    _male = p.$4;
    _query = '';
    _refresh();
    return 'تم ملء بيانات ${p.$1}';
  }

  /// آخر مريض اتسجل (زرار «استرجاع آخر بيانات مريض»).
  PatientRecord get lastPatient => patients.first;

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

  /// تأكيد الحجز (الشاشة بتتأكد من صحة الحقول الأول) ← شاشة «تم الحجز».
  /// بيرجّع رسالة خطأ لو الحجز مرفوض (عيادة مقفولة / السعة خلصت / مريض مكرر)، وإلا null.
  Future<String?> confirm(String name) async {
    final q = QueueControlModel.load(doctorKey: _doctorKey);
    if (q != null) {
      if (!q.clinicOpen) return 'العيادة مغلقة، افتحها الأول';
      if (q.entered + q.waitingCount >= q.capacity) return 'السعة اليومية اكتملت (${q.capacity} مريض)';
      final inQueue = [if (q.current != null) q.current!, if (q.next != null) q.next!, ...q.waiting];
      if (inQueue.any((e) => e.patientName == name)) return 'المريض ده موجود في الطابور بالفعل';
      // الحجز اليدوي (كاش) بيتضاف لطابور اليوم؛ الفلوس بتزيد لما يدخل العيادة
      final entry = QueueEntryModel(
        number: q.nextNumber,
        patientName: name,
        state: TicketState.waiting,
        payment: PaymentKind.cash,
        visitType: _visitTypes[_type],
        fee: _fees[_type],
      );
      await q.enqueue(entry, urgent: _urgent).save();
    } else {
      // مفيش طابور النهارده: منقولش «تم الحجز» ومفيش تذكرة اتضافت.
      return 'تعذر تحميل طابور اليوم، جرّب تاني';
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
