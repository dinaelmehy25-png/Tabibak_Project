    import 'package:equatable/equatable.dart';

import '../../../core/models/queue_ticket_model.dart';
import '../../../core/services/clinic_sync_service.dart';
import '../../../core/storage/hive_service.dart';

/// مريض واحد في طابور اليوم (بيتخزن في Hive كـ Map).
class QueueEntryModel extends Equatable {
  const QueueEntryModel({
    required this.number,
    required this.patientName,
    required this.state,
    this.payment = PaymentKind.none,
    this.visitType = 'كشف جديد',
    this.fee = 0,
    this.startedAt,
    this.patientId,
  });

  final int number;
  final String patientName;
  final TicketState state;
  final PaymentKind payment;
  final String visitType;
  final int fee;
  final DateTime? startedAt; // وقت دخوله للكشف

  /// حساب المريض (uid) لو التذكرة جاية من حجز بحد مسجل دخوله: الروشتة
  /// ونتيجة الكشف والسجل الطبي بيتقفلوا على الحساب ده.
  final String? patientId;

  /// نفس المريض بشكل QueueTicketModel المشترك (لـ QueueTicketTile).
  QueueTicketModel get ticket => QueueTicketModel(
      number: number, patientName: patientName, state: state, payment: payment);

  QueueEntryModel copyWith({TicketState? state, DateTime? startedAt}) => QueueEntryModel(
        number: number,
        patientName: patientName,
        state: state ?? this.state,
        payment: payment,
        visitType: visitType,
        fee: fee,
        startedAt: startedAt ?? this.startedAt,
        patientId: patientId,
      );

  factory QueueEntryModel.fromMap(Map m) {
    final j = Map<String, dynamic>.from(m);
    return QueueEntryModel(
      number: j['number'] as int,
      patientName: j['patient_name'] as String,
      state: TicketState.values.firstWhere((s) => s.name == j['state'],
          orElse: () => TicketState.waiting),
      payment: PaymentKind.values.firstWhere((p) => p.name == j['payment'],
          orElse: () => PaymentKind.none),
      visitType: j['visit_type'] as String? ?? 'كشف جديد',
      fee: j['fee'] as int? ?? 0,
      startedAt: j['started_at'] == null ? null : DateTime.parse(j['started_at'] as String),
      patientId: j['patientId']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'number': number,
        'patient_name': patientName,
        'state': state.name,
        'payment': payment.name,
        'visit_type': visitType,
        'fee': fee,
        'started_at': startedAt?.toIso8601String(),
        if (patientId != null) 'patientId': patientId,
      };

  @override
  List<Object?> get props => [number, patientName, state, payment, visitType, fee, startedAt, patientId];
}

/// طابور اليوم كله. كل العمليات (دخول، إنهاء، غياب...) دوال نقية بترجّع
/// نسخة جديدة، فتتجرّب بسهولة وبتستخدمها كل الـ cubits.
class QueueControlModel extends Equatable {
  const QueueControlModel({
    required this.clinicOpen,
    required this.capacity,
    required this.smartWaitlist,
    required this.current,
    required this.next,
    required this.waiting,
    required this.done,
    required this.absent,
    this.doctorKey = 'clinic',
    this.dateIso = '',
  });

  final bool clinicOpen;
  final int capacity; // أقصى عدد مرضى في اليوم
  final int smartWaitlist; // عدد المنتظرين في القائمة الذكية
  final QueueEntryModel? current; // جوه العيادة
  final QueueEntryModel? next; // التالي
  final List<QueueEntryModel> waiting;
  final List<QueueEntryModel> done; // الأحدث أولاً
  final List<QueueEntryModel> absent; // الأحدث أولاً

  /// الدكتور صاحب الطابور (uid) — 'clinic' = الطابور المشترك القديم.
  /// كل دكتور ليه دوكيومنت لوحده في اليوم: queue_days/<date>_<doctorKey>.
  final String doctorKey;

  /// تاريخ يوم الطابور (ISO yyyy-MM-dd) — فاضي = النهارده (الوضع القديم).
  final String dateIso;

  /// تاريخ الطابور الفعلي: النهارده لو الحقل فاضي.
  String get dayIso => dateIso.isEmpty ? _today() : dateIso;

  /// تاريخ النهارده ISO — الشاشة والكيوبت بيقارنوا بيه.
  static String todayIso() => _today();

  // ───────────── أرقام الشاشات ─────────────

  /// المنتظرين = التالي + باقي الانتظار.
  int get waitingCount => waiting.length + (next != null ? 1 : 0);

  /// اللي دخلوا = اللي خلّصوا + اللي جوه دلوقتي.
  int get entered => done.length + (current != null ? 1 : 0);

  /// إجمالي الكاش: بيزيد أول ما المريض يدخل العيادة (اللي جوه + اللي خلّصوا).
  /// تأكيد الحجز لوحده مبيزوّدش فلوس.
  int get cashTotal => [if (current != null) current!, ...done]
      .where((e) => e.payment == PaymentKind.cash)
      .fold<int>(0, (s, e) => s + e.fee);

  /// رقم التذكرة الجاي (أكبر رقم في اليوم + 1).
  int get nextNumber {
    final all = [if (current != null) current!, if (next != null) next!, ...waiting, ...done, ...absent];
    return all.fold<int>(0, (m, e) => e.number > m ? e.number : m) + 1;
  }

  // ───────────── العمليات ─────────────

  QueueControlModel setClinicOpen(bool open) => QueueControlModel(
      clinicOpen: open, capacity: capacity, smartWaitlist: smartWaitlist,
      current: current, next: next, waiting: waiting, done: done,
      absent: absent, doctorKey: doctorKey, dateIso: dateIso);

  /// التالي يدخل العيادة (لو مفيش حد جوه والعيادة مفتوحة).
  QueueControlModel enterNext({DateTime? now}) {
    final n = next;
    if (!clinicOpen || current != null || n == null) return this;
    return _rebuild(
      n.copyWith(state: TicketState.inside, startedAt: now ?? DateTime.now()),
      null, waiting, done, absent,
    )._fillNext();
  }

  /// المريض الحالي خلّص.
  QueueControlModel finishCurrent() {
    final c = current;
    if (c == null) return this;
    return _rebuild(null, next, waiting, [c.copyWith(state: TicketState.done), ...done], absent);
  }

  /// المريض الحالي يرجع أول الانتظار.
  QueueControlModel pauseCurrent() {
    final c = current;
    if (c == null) return this;
    return _rebuild(null, next, [c.copyWith(state: TicketState.waiting), ...waiting], done, absent)
        ._fillNext();
  }

  /// التالي غائب.
  QueueControlModel markNextAbsent() {
    final n = next;
    if (n == null) return this;
    return _rebuild(current, null, waiting, done, [n.copyWith(state: TicketState.absent), ...absent])
        ._fillNext();
  }

  /// تقديم/تأخير مريض في الانتظار (delta: -1 لفوق، +1 لتحت).
  QueueControlModel move(int index, int delta) {
    final j = index + delta;
    if (index < 0 || index >= waiting.length || j < 0 || j >= waiting.length) return this;
    final list = [...waiting];
    final t = list[index];
    list[index] = list[j];
    list[j] = t;
    return _rebuild(current, next, list, done, absent);
  }

  /// مريض من الانتظار يتسجل غائب.
  QueueControlModel markAbsent(int index) {
    if (index < 0 || index >= waiting.length) return this;
    final list = [...waiting];
    final t = list.removeAt(index);
    return _rebuild(current, next, list, done, [t.copyWith(state: TicketState.absent), ...absent]);
  }

  /// مريض جديد يتضاف للطابور (حجز يدوي). الطارئ بيدخل بعد التالي على طول.
  QueueControlModel enqueue(QueueEntryModel e, {bool urgent = false}) {
    final w = urgent ? [e, ...waiting] : [...waiting, e];
    return _rebuild(current, next, w, done, absent)._fillNext();
  }

  /// يخلّص الحالي ويدخّل التالي في خطوة واحدة (زرار الهوم).
  QueueControlModel advance({DateTime? now}) {
    if (!clinicOpen || next == null) return this;
    return finishCurrent().enterNext(now: now);
  }

  // ───────────── داخلي ─────────────

  QueueControlModel _rebuild(QueueEntryModel? current, QueueEntryModel? next,
          List<QueueEntryModel> waiting, List<QueueEntryModel> done, List<QueueEntryModel> absent) =>
      QueueControlModel(
          clinicOpen: clinicOpen, capacity: capacity, smartWaitlist: smartWaitlist,
          current: current, next: next, waiting: waiting, done: done,
          absent: absent, doctorKey: doctorKey, dateIso: dateIso);

  // لو مفيش «تالي»، أول واحد في الانتظار ياخد مكانه
  QueueControlModel _fillNext() {
    if (next != null || waiting.isEmpty) return this;
    return _rebuild(current, waiting.first.copyWith(state: TicketState.next),
        waiting.sublist(1), done, absent);
  }

  // ───────────── Hive ─────────────

  /// مفتاح الكاش المحلي لطابور دكتور: 'today' للمشترك (نفس القديم)،
  /// و'today:<doctorKey>' لطابور النهارده، و'day:<date>_<doctorKey>'
  /// ليوم جاي (من ClinicSyncService).
  static String cacheKeyFor(String doctorKey, [String? dateIso]) =>
      ClinicSyncService.queueCacheKey(doctorKey, dateIso);

  factory QueueControlModel.fromMap(Map m) {
    final j = Map<String, dynamic>.from(m);
    QueueEntryModel? one(Object? v) => v is Map ? QueueEntryModel.fromMap(v) : null;
    List<QueueEntryModel> many(Object? v) =>
        [for (final e in (v as List? ?? const [])) QueueEntryModel.fromMap(e as Map)];
    return QueueControlModel(
      clinicOpen: j['clinic_open'] as bool? ?? true,
      capacity: j['capacity'] as int? ?? 20,
      smartWaitlist: j['smart_waitlist'] as int? ?? 0,
      current: one(j['current']),
      next: one(j['next']),
      waiting: many(j['waiting']),
      done: many(j['done']),
      absent: many(j['absent']),
      doctorKey: j['doctorKey'] as String? ?? 'clinic',
      dateIso: j['date'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'clinic_open': clinicOpen,
        'capacity': capacity,
        'smart_waitlist': smartWaitlist,
        'current': current?.toMap(),
        'next': next?.toMap(),
        'waiting': [for (final e in waiting) e.toMap()],
        'done': [for (final e in done) e.toMap()],
        'absent': [for (final e in absent) e.toMap()],
        'doctorKey': doctorKey,
        'date': dayIso,
      };

  /// طابور يوم من Hive (null لو مفيش). doctorKey يحدد طابور أنهي دكتور
  /// وdateIso يحدد أنهي يوم — الافتراضيات 'clinic' والنهارده = السلوك
  /// القديم بالظبط. كاش طابور دكتور أو يوم تاني ميرجعش.
  static QueueControlModel? load({String doctorKey = 'clinic', String? dateIso}) {
    final day = (dateIso == null || dateIso.isEmpty) ? _today() : dateIso;
    final raw = HiveService.box(HiveService.queue).get(cacheKeyFor(doctorKey, day));
    if (raw is! Map) return null;
    // طابور يوم تاني = مفيش طابور لليوم المطلوب (بيتبدل ببيانات يومه)
    if (raw['date'] != day) return null;
    final m = QueueControlModel.fromMap(raw);
    if (m.doctorKey != doctorKey) return null;
    return m;
  }

  /// بيحفظ محلي في Hive (الكاش) ويبعت نفس النسخة لـ Firestore عشان
  /// باقي الأجهزة (المريض والدكتور) تشوف نفس الطابور لحظيًا. الوجهة
  /// بتتحدد من doctorKey جوه الماب — دوكيومنت الدكتور ده بس.
  Future<void> save() async {
    final map = toMap();
    await HiveService.box(HiveService.queue).put(cacheKeyFor(doctorKey, dayIso), map);
    await ClinicSyncService.pushQueueMap(map);
  }

  /// طابور فاضي لليوم ده (أول تشغيل قبل ما حد يحجز) — بدل البيانات التجريبية.
  factory QueueControlModel.emptyToday({String doctorKey = 'clinic'}) =>
      QueueControlModel(
        clinicOpen: true,
        capacity: 20,
        smartWaitlist: 0,
        current: null,
        next: null,
        waiting: const [],
        done: const [],
        absent: const [],
        doctorKey: doctorKey,
      );

  /// طابور فاضي ليوم معين — للعرض بس في محوّل الأيام (مابيتسجّلش لوحده
  /// عشان منعملش دوكيومنت فاضي في Firestore ليوم لسه ماجاش).
  factory QueueControlModel.emptyFor(String dateIso, {String doctorKey = 'clinic'}) =>
      QueueControlModel(
        clinicOpen: true,
        capacity: 20,
        smartWaitlist: 0,
        current: null,
        next: null,
        waiting: const [],
        done: const [],
        absent: const [],
        doctorKey: doctorKey,
        dateIso: dateIso,
      );

  // تاريخ النهارده «2026-11-26»
  static String _today() => DateTime.now().toIso8601String().substring(0, 10);

  /// بيانات تجريبية لحد ما الـ backend يتوصل.
  factory QueueControlModel.sample() => QueueControlModel(
        clinicOpen: true,
        capacity: 20,
        smartWaitlist: 3,
        current: QueueEntryModel(
          number: 10, patientName: 'محمود عبد العزيز', state: TicketState.inside,
          payment: PaymentKind.online, fee: 350,
          startedAt: DateTime.now().subtract(const Duration(minutes: 10)),
        ),
        next: const QueueEntryModel(
          number: 11, patientName: 'أحمد السيد علي', state: TicketState.next,
          payment: PaymentKind.cash, fee: 350,
        ),
        waiting: const [
          QueueEntryModel(number: 12, patientName: 'منى محمود', state: TicketState.waiting,
              payment: PaymentKind.online, fee: 350),
          QueueEntryModel(number: 13, patientName: 'هاني فتحي', state: TicketState.waiting,
              payment: PaymentKind.cash, fee: 350),
          QueueEntryModel(number: 14, patientName: 'سلمى إبراهيم', state: TicketState.waiting,
              payment: PaymentKind.online, fee: 350),
          QueueEntryModel(number: 15, patientName: 'يوسف رمضان', state: TicketState.waiting,
              payment: PaymentKind.cash, visitType: 'إعادة / استشارة', fee: 150),
        ],
        done: const [
          QueueEntryModel(number: 9, patientName: 'ليلى حسين', state: TicketState.done,
              payment: PaymentKind.cash, fee: 350),
          QueueEntryModel(number: 8, patientName: 'كريم عادل', state: TicketState.done,
              payment: PaymentKind.cash, fee: 350),
          QueueEntryModel(number: 7, patientName: 'نادية سمير', state: TicketState.done,
              payment: PaymentKind.online, fee: 350),
          QueueEntryModel(number: 5, patientName: 'هدى مصطفى', state: TicketState.done,
              payment: PaymentKind.cash, fee: 350),
          QueueEntryModel(number: 4, patientName: 'خالد حسن', state: TicketState.done,
              payment: PaymentKind.cash, visitType: 'إعادة / استشارة', fee: 150),
          QueueEntryModel(number: 2, patientName: 'عمر فاروق', state: TicketState.done,
              payment: PaymentKind.cash, fee: 350),
          QueueEntryModel(number: 1, patientName: 'منى فؤاد', state: TicketState.done,
              payment: PaymentKind.online, fee: 350),
        ],
        absent: const [
          QueueEntryModel(number: 6, patientName: 'عمرو خالد', state: TicketState.absent),
          QueueEntryModel(number: 3, patientName: 'رحاب منصور', state: TicketState.absent),
        ],
      );

  @override
  List<Object?> get props =>
      [clinicOpen, capacity, smartWaitlist, current, next, waiting, done, absent, doctorKey, dateIso];
}