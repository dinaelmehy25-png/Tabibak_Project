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
    this.appointmentMinutes,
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

  /// وقت الموعد بالدقايق من نص الليل (null = مفيش موعد محدد، زي الحجز
  /// اليدوي). ترقيم التذاكر بيمشي على الترتيب ده مش على ترتيب الحجز.
  final int? appointmentMinutes;

  /// «04:30 م» من [appointmentMinutes]، و'—' لو مفيش وقت.
  String get appointmentLabel {
    final m = appointmentMinutes;
    if (m == null) return '—';
    final h24 = (m ~/ 60) % 24;
    final suffix = h24 < 12 ? 'ص' : 'م';
    var h = h24 % 12;
    if (h == 0) h = 12;
    return '${h.toString().padLeft(2, '0')}:'
        '${(m % 60).toString().padLeft(2, '0')} $suffix';
  }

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
        appointmentMinutes: appointmentMinutes,
      );

  /// نسخة برقم تاني (الترقيم بترتيب الوقت في [QueueControlModel.renumber]).
  QueueEntryModel withNumber(int value) => QueueEntryModel(
        number: value,
        patientName: patientName,
        state: state,
        payment: payment,
        visitType: visitType,
        fee: fee,
        startedAt: startedAt,
        patientId: patientId,
        appointmentMinutes: appointmentMinutes,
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
      appointmentMinutes: (j['appointment_minutes'] as num?)?.toInt(),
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
        if (appointmentMinutes != null)
          'appointment_minutes': appointmentMinutes,
      };

  @override
  List<Object?> get props => [
        number,
        patientName,
        state,
        payment,
        visitType,
        fee,
        startedAt,
        patientId,
        appointmentMinutes,
      ];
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

  /// نفس الطابور بسعة يومية مختلفة (بتتاخد من عدد الكشف اليومي للدكتور).
  QueueControlModel withCapacity(int value) => QueueControlModel(
      clinicOpen: clinicOpen,
      capacity: value,
      smartWaitlist: smartWaitlist,
      current: current,
      next: next,
      waiting: waiting,
      done: done,
      absent: absent,
      doctorKey: doctorKey,
      dateIso: dateIso);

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

  /// المريض الحالي يرجع الانتظار في مكانه بترتيب وقت موعده.
  QueueControlModel pauseCurrent() {
    final c = current;
    if (c == null) return this;
    return _rebuild(
            null,
            next,
            _sortedByAppointment(
                [c.copyWith(state: TicketState.waiting), ...waiting]),
            done,
            absent)
        ._fillNext();
  }

  /// التالي غائب.
  QueueControlModel markNextAbsent() {
    final n = next;
    if (n == null) return this;
    return _rebuild(current, null, waiting, done, [n.copyWith(state: TicketState.absent), ...absent])
        ._fillNext();
  }

  /// تقديم/تأخير مريض في الانتظار (delta: -1 لفوق، +1 لتحت). أرقام التذكرة
  /// بتتبدّل مع الصفوف، فاللي بيطلع فوق بياخد رقم اللي كان فوقه — الترتيب
  /// اليدوي بيفضل متسق مع الأرقام المعروضة.
  QueueControlModel move(int index, int delta) {
    final j = index + delta;
    if (index < 0 || index >= waiting.length || j < 0 || j >= waiting.length) return this;
    final list = [...waiting];
    final a = list[index];
    final b = list[j];
    list[index] = b.withNumber(a.number);
    list[j] = a.withNumber(b.number);
    return _rebuild(current, next, list, done, absent);
  }

  /// مريض من الانتظار يتسجل غائب.
  QueueControlModel markAbsent(int index) {
    if (index < 0 || index >= waiting.length) return this;
    final list = [...waiting];
    final t = list.removeAt(index);
    return _rebuild(current, next, list, done, [t.copyWith(state: TicketState.absent), ...absent]);
  }

  /// أكبر رقم مستخدم في اليوم (جوه + اللي خلّص + الغايب). الترقيم الجديد
  /// بيبدأ بعده، فمفيش رقم بيتكرر ومفيش رقم قديم بيتغير.
  int _maxUsedNumber() => [
        if (current != null) current!.number,
        ...done.map((e) => e.number),
        ...absent.map((e) => e.number),
      ].fold<int>(0, (m, n) => n > m ? n : m);

  /// ترتيب الصفوف بوقت الموعد — مصدر الحقيقة الوحيد لترتيب الانتظار:
  /// الأقدم وقتًا الأول، واللي من غير موعد آخر القايمة، والوقت المتساوي
  /// بيرجع لرقم التذكرة (الأقدم رقمًا الأول) عشان الترتيب يبقى ثابت.
  static int _byAppointment(QueueEntryModel a, QueueEntryModel b) {
    final am = a.appointmentMinutes;
    final bm = b.appointmentMinutes;
    if (am == bm) return a.number.compareTo(b.number); // نفس الوقت
    if (am == null) return 1; // من غير موعد: آخر القايمة
    if (bm == null) return -1;
    return am.compareTo(bm);
  }

  /// نسخة من القايمة مرتبة بوقت الموعد.
  static List<QueueEntryModel> _sortedByAppointment(
      List<QueueEntryModel> list) {
    final out = List<QueueEntryModel>.of(list);
    out.sort(_byAppointment);
    return out;
  }

  /// إعادة ترقيم اللي لسه ما اتكشفش (التالي + الانتظار) بترتيب وقت الموعد،
  /// وترتيب القايمة نفسها بيمشي على نفس الترتيب: الرقم والصف من مصدر واحد،
  /// فمفيش رقم في النص أقل من اللي فوقه. اللي جوه واللي خلّص والغايب أرقامهم
  /// ثابتة. [keepNext] بيثبّت «التالي» الحالي مكانه (زي الطارئ) ويرتّب
  /// الانتظار بس.
  QueueControlModel renumber({bool keepNext = false}) {
    final head = next;
    final ordered = head == null
        ? _sortedByAppointment(waiting)
        : (keepNext
            ? <QueueEntryModel>[head, ..._sortedByAppointment(waiting)]
            : _sortedByAppointment(<QueueEntryModel>[head, ...waiting]));
    if (ordered.isEmpty) return this;
    var n = _maxUsedNumber() + 1;
    final out = [for (final e in ordered) e.withNumber(n++)];
    final hasNext = head != null;
    return _rebuild(
      current,
      hasNext ? out.first : null,
      hasNext ? out.sublist(1) : out,
      done,
      absent,
    );
  }

  /// مريض جديد يتضاف للطابور. بيقعد في مكانه بترتيب وقت الموعد، والأرقام
  /// بتتعاد بترتيب الوقت.
  ///
  /// «التالي» بيفضل الأقدم وقتًا: لو الجديد وقته أقدم من التالي الحالي (أو
  /// مفيش تالي، أو طارئ) بياخد هو مكان «التالي»، والتالي القديم يرجع أول
  /// قايمة الانتظار.
  QueueControlModel enqueue(QueueEntryModel e, {bool urgent = false}) {
    final w = [...waiting];
    final m = e.appointmentMinutes;
    var at = w.length;
    if (m != null) {
      final i = w.indexWhere((x) {
        final xm = x.appointmentMinutes;
        return xm != null && xm > m;
      });
      if (i >= 0) at = i;
    }
    w.insert(at, e);

    var n = next;
    var rest = w;
    final nTime = n?.appointmentMinutes;
    final takesNext = urgent ||
        n == null ||
        (m != null && (nTime == null || m < nTime));
    if (takesNext) {
      final old = n;
      n = e;
      rest = [if (old != null) old, ...w];
      rest.removeWhere((x) => identical(x, e));
    }
    return _rebuild(current, n, rest, done, absent).renumber(keepNext: urgent);
  }

  /// «المريض التالي» يرجع للانتظار قبل ما يدخل العيادة: بيرجع لمكانه بترتيب
  /// وقت الموعد (مش أول القايمة)، واللي وقته الأقدم هو اللي يبقى «التالي».
  QueueControlModel returnNextToWaiting() {
    final n = next;
    if (n == null) return this;
    final list = _sortedByAppointment(
        <QueueEntryModel>[n.copyWith(state: TicketState.waiting), ...waiting]);
    final promoted = list.first.copyWith(state: TicketState.next);
    return _rebuild(current, promoted, list.sublist(1), done, absent)
        .renumber(keepNext: true);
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

  // لو مفيش «تالي»، اللي وقته الأقدم في الانتظار ياخد مكانه (مش أول
  // القايمة: الترتيب اليدوي ممكن يكون مقدّم حد وقته متأخر).
  QueueControlModel _fillNext() {
    if (next != null || waiting.isEmpty) return this;
    final list = _sortedByAppointment(waiting);
    return _rebuild(current, list.first.copyWith(state: TicketState.next),
        list.sublist(1), done, absent);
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