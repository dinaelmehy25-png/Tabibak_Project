import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../storage/hive_service.dart';
import '../../features/patient/models/medical_record_model.dart';

/// طبقة المزامنة مع Firestore.
///
/// الداتا المشتركة (الطابور، المواعيد، قائمة الانتظار الذكية، طلبات الحجز،
/// الإشعارات) بقت بتتخزن في Firestore، وHive بقى كاش محلي بيتملى منها.
/// الشاشات والـ cubits بتقرا من Hive وبتسمع عليه زي ما هي، فأي تغيير من
/// أي جهاز تاني يظهر عندها لحظيًا من غير ما تتغير.
///
/// الكتابة بتتم في الاتجاهين:
///   الجهاز بيكتب في Hive زي الأول + بينادي دوال الـ push هنا.
///   الـ listeners هنا بتسمع Firestore وبتكتب أي جديد في Hive.
///
/// لو Firebase مش متظبط أو مفيش نت، كل الدوال بتسكت من غير ما تضرب
/// والتطبيق يفضل شغال على Hive لوكال.
class ClinicSyncService {
  ClinicSyncService._();

  /// العيادة المشتركة. مؤقتًا id ثابت لحد ما تسجيل الدخول يتربط ويبقى لكل
  /// عيادة/دكتور id حقيقي (يكون uid بتاع الدكتور مثلاً).
  static const clinicId = 'main';

  /// مفتاح المريض الحالي = حسابه (uid). قبل تسجيل الدخول بيبقى
  /// 'patient:me' (الوضع القديم/الديمو). كل بيانات المريض في المزامنة
  /// (مواعيد، قوائم انتظار، روشتات، سجل طبي، إشعارات) متقفولة على حسابه:
  /// مفيش جهاز يشوف أو يكتب على بيانات مريض تاني.
  static String get patientKey =>
      'patient:${FirebaseAuth.instance.currentUser?.uid ?? 'me'}';

  /// قنوات الإشعارات اللي الجهاز بيسمعها: قناة كل دور بالـ uid بتاع الحساب
  /// الحالي، وزيادة قناة دكتور المساعدة ('doctor:<uid بتاعه>') عشان تنبيهات
  /// العيادة (زي مكان اتفتح لقائمة الانتظار) توصل للمساعدة والدكتور الاتنين.
  static List<String> get _ownerKeys {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'me';
    final keys = <String>['doctor:$uid', 'assistant:$uid', 'patient:$uid'];
    final docId = HiveService.assistantDoctorId?.trim() ?? '';
    if (docId.isNotEmpty && docId != uid) keys.add('doctor:$docId');
    return keys;
  }

  static FirebaseFirestore? _db;
  static final List<StreamSubscription<dynamic>> _subs = [];
  static bool _started = false;

  /// اشتراك طوابير الأيام — مش جوه _subs لأنه بيتعاد ربطه لوحده مع بداية
  /// كل يوم جديد.
  static StreamSubscription<dynamic>? _queueSub;

  /// تاريخ اليوم اللي اشتراك الطوابير متظبط عليه (ISO yyyy-MM-dd).
  static String _queueArmedDate = '';

  /// مؤقت منتصف الليل: بيعيد ربط اشتراك الطوابير أول لحظة من اليوم الجديد.
  static Timer? _midnightTimer;

  /// مراقب دورة حياة التطبيق (شبكة أمان بداية اليوم).
  static final _QueueDayLifecycleWatcher _lifecycle =
      _QueueDayLifecycleWatcher();
  static bool _watcherAdded = false;

  /// true لو Firebase متظبط ونقدر نستخدم Firestore.
  static bool get _ready {
    try {
      if (Firebase.apps.isEmpty) return false;
      _db ??= FirebaseFirestore.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  static CollectionReference<Map<String, dynamic>> _col(String path) =>
      _db!.collection(path);

  /// إعادة تشغيل الـ listeners بعد تسجيل دخول/خروج أو تغيّر الحساب، عشان
  /// الاستعلامات المربوطة بالـ uid (بيانات المريض وقنوات الإشعارات) تتبدل
  /// للحساب الجديد. بينادى من AuthCubit بعد الدخول والخروج.
  static Future<void> restart() async {
    if (!_started) return;
    for (final s in List<StreamSubscription<dynamic>>.from(_subs)) {
      try {
        await s.cancel();
      } catch (_) {}
    }
    _subs.clear();
    // اشتراك الطوابير ومؤقت منتصف الليل برة _subs — بيتنضفوا لوحدهم.
    try {
      await _queueSub?.cancel();
    } catch (_) {}
    _queueSub = null;
    _midnightTimer?.cancel();
    _midnightTimer = null;
    _queueArmedDate = '';
    _started = false;
    await start();
  }

  /// مفتاح قناة إشعارات دور معيّن لحساب معيّن: ownerKeyFor('patient', uid).
  static String ownerKeyFor(String role, String uid) => '$role:$uid';

  static String _today() => DateTime.now().toIso8601String().substring(0, 10);

  // ───────────── مسارات Firestore ─────────────
  // clinics/main/queue_days/2026-11-28_<doctorKey> → طابور يوم واحد لدكتور
  //     واحد (دوكيومنت لكل دكتور لكل يوم؛ القديم بدون لاحقة = طابور 'clinic')
  // clinics/main/appointments/{id}       → مواعيد المريض القادمة
  // clinics/main/smart_waitlist/{id}     → قائمة الانتظار الذكية
  // clinics/main/booking_requests/{id}   → طلبات حجز الكاش (للمساعد)
  // clinics/main/slot_holds/{id}         → حجز المعاد المؤقت (10 دقائق)
  // clinics/main/doctors/{id}            → الدكاترة المنشورين (بروفايل + جدول)
  // clinics/main/notifications/{id}      → إشعارات كل الأدوار (حقل ownerKey)
  // clinics/main/prescriptions/{id}      → الروشتات المبعوتة للمريض (حقل patientKey)
  // clinics/main/consultations/{id}      → نتيجة كل جلسة كشف (تشخيص وملاحظات)
  // clinics/main/patient_records/{key}   → سجل المريض المشترك (دوكيومنت لكل مريض)

  /// مفتاح كاش الطابور المحلي لكل دكتور: 'today' للطابور المشترك (نفس
  /// المفتاح القديم، فالتوافقية محفوظة)، و'today:<doctorKey>' لطابور
  /// النهارده لدكتور معين، و'day:<date>_<doctorKey>' لطابور يوم جاي
  /// (محوّل الأيام في شاشة الطابور التفاعلي).
  static String queueCacheKey(String doctorKey, [String? dateIso]) {
    final d = dateIso?.trim() ?? '';
    if (d.isEmpty || d == _today()) {
      return doctorKey == 'clinic' ? 'today' : 'today:$doctorKey';
    }
    return 'day:${d}_$doctorKey';
  }

  /// تواريخ الأيام السبعة الجاية (من النهارده) ISO — listener الطوابير
  /// بيسمع عليها عشان شاشة الطابور التفاعلي تعرض الأيام الجاية.
  static List<String> _next7Days() => [
        for (var i = 0; i < 7; i++)
          DateTime.now()
              .add(Duration(days: i))
              .toIso8601String()
              .substring(0, 10),
      ];

  /// مفتاح الدكتور لدوكيومنت الطابور من id الدكتور المنشور
  /// ('doctor:<uid>' ← '<uid>'). الفاضي/غير المعروف ← 'clinic' (المشترك).
  static String queueDoctorKey(String? doctorId) {
    final id = doctorId?.trim() ?? '';
    if (id.isEmpty) return 'clinic';
    return id.startsWith('doctor:') ? id.substring(7) : id;
  }

  /// دوكيومنت طابور يوم معين لدكتور معين: queue_days/<date>_<doctorKey>.
  /// دوكيومنتات اليوم القديمة (id = التاريخ بس) بتفضل شغالة كطابور 'clinic'.
  static String _queueDocPathFor(String doctorKey, [String? dateIso]) =>
      'clinics/$clinicId/queue_days/${dateIso ?? _today()}_$doctorKey';
  static String get _appointmentsPath => 'clinics/$clinicId/appointments';
  static String get _waitlistPath => 'clinics/$clinicId/smart_waitlist';
  static String get _bookingRequestsPath =>
      'clinics/$clinicId/booking_requests';
  static String get _slotHoldsPath => 'clinics/$clinicId/slot_holds';
  static String get _doctorsPath => 'clinics/$clinicId/doctors';
  static String get _notificationsPath => 'clinics/$clinicId/notifications';
  static String get _prescriptionsPath => 'clinics/$clinicId/prescriptions';
  static String get _consultationsPath => 'clinics/$clinicId/consultations';
  static String get _patientRecordsPath => 'clinics/$clinicId/patient_records';

  /// «04:30 م» / «16:30» → دقايق من نص الليل (null لو مش مفهوم). ترقيم
  /// التذاكر بيمشي على الوقت، فالساعة النصية بتتحول لرقم يتقارن.
  static int? minutesOfTimeLabel(String? label) {
    final s = (label ?? '').trim();
    if (s.isEmpty) return null;
    final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(s);
    if (m == null) return null;
    var h = int.tryParse(m.group(1) ?? '') ?? -1;
    final mm = int.tryParse(m.group(2) ?? '') ?? -1;
    if (h < 0 || h > 23 || mm < 0 || mm > 59) return null;
    final lower = s.toLowerCase();
    final pm = s.contains('م') || lower.contains('pm');
    final am = s.contains('ص') || lower.contains('am');
    if (pm && h < 12) h += 12;
    if (am && h == 12) h = 0;
    return h * 60 + mm;
  }

  // ───────────── التشغيل (ينادي مرة واحدة من main) ─────────────

  /// يربط اشتراك طوابير الأيام على نافذة الأيام السبعة الحالية.
  /// بيتنادى من start()، ومن منتصف الليل (بداية يوم جديد)، ومن فحص
  /// الاستئناف. كل مرة بيلغي الاشتراك القديم ويربط واحد جديد، فالنافذة
  /// بتتحرك مع اليوم الجديد من غير ما نعتمد على وقت فتح التطبيق.
  static void _armQueueListener() {
    if (!_ready) return;
    unawaited(_queueSub?.cancel());
    _queueSub = null;
    _queueArmedDate = _today();
    _queueSub = _col('clinics/$clinicId/queue_days')
        .where('date', whereIn: _next7Days())
        .snapshots()
        .listen((snap) {
      final box = HiveService.box(HiveService.queue);
      final today = _today();
      Map<String, dynamic>? legacy;
      final perDoctor = <String, Map<String, dynamic>>{};
      final futureDocs = <String, Map<String, dynamic>>{};
      for (final doc in snap.docs) {
        final data = doc.data();
        final key = data['doctorKey']?.toString() ?? '';
        final date = data['date']?.toString() ?? today;
        if (date == today) {
          if (key.isEmpty) {
            legacy = data; // دوكيومنت قديم من غير doctorKey
          } else {
            perDoctor[key] = data;
          }
        } else {
          // طابور يوم جاي: بيتكاش بمفتاح اليوم عشان محوّل الأيام في شاشة
          // الطابور التفاعلي يعرضه، من غير ما يقرب من كاش النهارده.
          futureDocs[queueCacheKey(key.isEmpty ? 'clinic' : key, date)] = data;
        }
      }
      // الأولوية لدوكيومنت <date>_clinic الجديد لو موجود، وإلا القديم
      final clinicDoc = perDoctor.remove('clinic') ?? legacy;
      if (clinicDoc != null) {
        perDoctor['clinic'] = clinicDoc;
      }
      final seen = <String>{};
      for (final e in perDoctor.entries) {
        _putIfChanged(box, queueCacheKey(e.key), e.value);
        seen.add(queueCacheKey(e.key));
      }
      for (final e in futureDocs.entries) {
        _putIfChanged(box, e.key, e.value);
        seen.add(e.key);
      }
      // تنضيف: أي طابور متكاش محليًا ومبقاش ضمن الأيام المعروضة (يوم قديم
      // أو عدّى) يتمسح عشان الشاشات متعرضش طابور يوم فات.
      for (final k in box.keys) {
        final ks = k.toString();
        if ((ks.startsWith('today') || ks.startsWith('day:')) &&
            !seen.contains(ks)) {
          unawaited(box.delete(k));
        }
      }
    }, onError: (Object e) => debugPrint('SYNC queue: $e'));
  }

  /// مؤقت منتصف الليل: بيعيد ربط اشتراك الطوابير أول لحظة من اليوم الجديد
  /// (00:00:01 بالتوقيت المحلي) عشان اليوم الجديد يبدأ من نص الليل نفسه،
  /// مش من وقت ما التطبيق يتفتح. بعد كل ربط بيعيد جدولة نفسه لليوم اللي بعده.
  static void _scheduleMidnightReArm() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    // ثانية زيادة عشان نضمن إن _today() بقى اليوم الجديد
    final wait = nextMidnight.difference(now) + const Duration(seconds: 1);
    _midnightTimer = Timer(wait, () {
      _armQueueListener();
      _scheduleMidnightReArm();
    });
  }

  /// شبكة أمان: لو مؤقت منتصف الليل ماجاش (الجهاز نايم أو التطبيق كان في
  /// الخلفية) أول ما التطبيق يرجع بنقارن تاريخ الربط بالنهارده ونعيد الربط
  /// لو اليوم اتغير. مابيعملش حاجة لو اليوم زي ما هو.
  static void _reArmIfDayChanged() {
    if (!_started) return;
    if (_queueArmedDate == _today()) return;
    _armQueueListener();
    _scheduleMidnightReArm();
  }

  /// مراقب دورة حياة التطبيق (مرة واحدة بس) لشبكة أمان بداية اليوم.
  static void _watchAppResume() {
    if (_watcherAdded) return;
    try {
      WidgetsBinding.instance.addObserver(_lifecycle);
      _watcherAdded = true;
    } catch (e) {
      debugPrint('SYNC lifecycle watcher skipped: $e');
    }
  }

  /// يبدأ الاستماع على Firestore ويملا Hive بأي تغيير جاي من جهاز تاني.
  /// بينادي مرة واحدة بعد Firebase.initializeApp. لو Firestore مش متفعل
  /// في الكونسول هيسكت والتطبيق يشتغل محلي عادي.
  static Future<void> start() async {
    if (_started || !_ready) return;
    _started = true;
    // طوابير الأسبوع الجاي: دوكيومنت لكل دكتور لكل يوم
    // (queue_days/<date>_<doctorKey>) والدوكيومنت القديم (بدون doctorKey)
    // بيتعامل كطابور 'clinic' المشترك. طابور النهارده بيتكاش بمفاتيحه
    // القديمة، والأيام الجاية بمفتاح 'day:<date>_<doctorKey>' — كل دكتور
    // بيتكاش لوحده عشان كل دور يشوف طابور دكتوره بس.
    _armQueueListener();
    _scheduleMidnightReArm();
    _watchAppResume();

    // مواعيد المريض القادمة (اللي بتخص الحساب ده بس — patientKey = uid)
    _subs.add(_col(_appointmentsPath)
        .where('patientKey', isEqualTo: patientKey)
        .snapshots()
        .listen((snap) {
      final items = [for (final d in snap.docs) d.data()]
        ..sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
      // أول تشغيل بعد ربط الـ uid: السيرفر لسه فاضي للحساب ده — منمسحش
      // الكاش المحلي، أول push من الجهاز هيملاه بالبيانات الموجودة.
      if (items.isEmpty) return;
      _putIfChanged(HiveService.box(HiveService.appointments),
          'my_upcoming_appointments', items);
    }, onError: (Object e) => debugPrint('SYNC appointments: $e')));

    // قائمة الانتظار الذكية: المساعد يشوف الكل، المريض يشوف بتاعه
    _subs.add(_col(_waitlistPath).snapshots().listen((snap) {
      // بنحتفظ بـ id الدوكيومنت مع كل عنصر: الحذف من السيرفر بيتم بالـ id
      // (removedBetween + _upsertCollection)، ولما الكاش المحلي كان بيتكتب
      // من غير id كان «الخروج من القائمة» بيبعت removed فاضي، فدوكيومنت
      // الطلب بيفضل على Firestore والمساعد يفضل شايفه.
      final all = [
        for (final d in snap.docs) {'id': d.id, ...d.data()}
      ]..sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
      final box = HiveService.box(HiveService.appointments);
      _putIfChanged(box, 'smart_waitlist', [
        for (final m in all)
          {
            'id': m['id'],
            'patientName': m['patientName'],
            'doctorName': m['doctorName'],
            'patientId': m['patientId'],
            'doctorId': m['doctorId'],
            'date': m['requestedDate'] ?? m['date'],
            'requestedDate': m['requestedDate'] ?? m['date'],
            'consultationType': m['consultationType'],
            'joinedAt': m['joinedAt'],
          },
      ]);
      final myQueues = [
        for (final m in all)
          if (m['patientKey'] == patientKey)
            // التاريخ بيتخزن في الدوكيومنت باسم date؛ بنحطه كمان باسم
            // requestedDate اللي الشاشات بتقراه
            {...m, 'requestedDate': m['requestedDate'] ?? m['date']},
      ];
      // الحذف لازم يوصل للكاش: لو آخر طلب اتحذف (قبول موعد أو خروج من
      // القايمة) السيرفر بيرجع فاضي، والشرط القديم (myQueues.isNotEmpty)
      // كان بيسيب الصف القديم في الكاش للأبد والكارت يفضل ظاهر. الحماية
      // الوحيدة الباقية: أول ربط للحساب قبل ما يبقى ليه طلب على السيرفر،
      // وبعد أول مرة نشوف فيها طلب للسيرفر (العلم مخزّن في نفس الـ box)
      // الفاضي معناه «اتشال».
      final seenKey = 'waitlist_seen:$patientKey';
      final seenBefore = box.get(seenKey, defaultValue: false) == true;
      if (myQueues.isNotEmpty) {
        if (!seenBefore) box.put(seenKey, true);
        _putIfChanged(box, 'my_active_queues', myQueues);
      } else if (seenBefore) {
        _putIfChanged(box, 'my_active_queues', const []);
      }
    }, onError: (Object e) => debugPrint('SYNC waitlist: $e')));

    // طلبات حجز الكاش للمساعد
    _subs.add(_col(_bookingRequestsPath).snapshots().listen((snap) {
      final items = [for (final d in snap.docs) d.data()]
        ..sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
      _putIfChanged(HiveService.box(HiveService.appointments),
          'cash_approval_requests', items);
    }, onError: (Object e) => debugPrint('SYNC booking_requests: $e')));

    // حجوزات المعاد المؤقتة (slot holds): الكل يشوف الكل عشان المعاد المحجوز
    // يظهر مشطوب عند باقي المرضى لحظيًا
    _subs.add(_col(_slotHoldsPath).snapshots().listen((snap) {
      final items = [for (final d in snap.docs) d.data()]
        ..sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
      _putIfChanged(
          HiveService.box(HiveService.appointments), 'slot_holds', items);
    }, onError: (Object e) => debugPrint('SYNC slot_holds: $e')));

    // الدكاترة المنشورين (بروفايل + جدول مواعيد): دليل الأطباء وشاشة الحجز
    _subs.add(_col(_doctorsPath).snapshots().listen((snap) {
      final items = [for (final d in snap.docs) d.data()]
        ..sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
      _putIfChanged(HiveService.box(HiveService.appointments),
          'published_doctors', items);
    }, onError: (Object e) => debugPrint('SYNC doctors: $e')));

    // الروشتات اللي الدكتور بعتها للمريض ده
    _subs.add(_col(_prescriptionsPath)
        .where('patientKey', isEqualTo: patientKey)
        .snapshots()
        .listen((snap) {
      unawaited(_receivePrescriptions([for (final d in snap.docs) d.data()]));
    }, onError: (Object e) => debugPrint('SYNC prescriptions: $e')));

    // سجل المريض المشترك (المستندات اللي المريض رفعها + ملاحظات الدكتور)
    _subs.add(
        _db!.doc('$_patientRecordsPath/$patientKey').snapshots().listen((snap) {
      final data = snap.data();
      if (data == null) return;
      _receivePatientRecord(data);
    }, onError: (Object e) => debugPrint('SYNC patient_records: $e')));

    // إشعارات كل الأدوار (كل جهاز بيستقبل التلاتة لحد ما الـ auth يتربط)
    for (final owner in _ownerKeys) {
      _subs.add(_col(_notificationsPath)
          .where('ownerKey', isEqualTo: owner)
          .snapshots()
          .listen((snap) {
        final items = [for (final d in snap.docs) d.data()]
          ..sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
        _putIfChanged(
            HiveService.box(HiveService.notifications), 'list:$owner', items);
        // تأكيد/رفض طلب الكاش من المساعد يتطبق على موعد المريض مباشرة
        if (owner == patientKey) unawaited(_applyBookingOutcomes(items));
      }, onError: (Object e) => debugPrint('SYNC notifications: $e')));
    }
  }

  /// لما المساعد يقبل/يرفض طلب حجز كاش: الإشعار بيحمل appointmentId، فنحدّث
  /// موعد المريض (تأكيد + رقم الطابور، أو نقل للملغاة) ونحرر قفل المعاد.
  static Future<void> _applyBookingOutcomes(
      List<Map<String, dynamic>> items) async {
    try {
      final box = HiveService.box(HiveService.appointments);
      final rawUpcoming = box.get('my_upcoming_appointments');
      if (rawUpcoming is! List) return;
      final upcoming = [
        for (final e in rawUpcoming)
          if (e is Map) Map<String, dynamic>.from(e),
      ];
      final cancelled = [
        for (final e
            in (box.get('my_cancelled_appointments') as List? ?? const []))
          if (e is Map) Map<String, dynamic>.from(e),
      ];
      final holds = [
        for (final e in (box.get('slot_holds') as List? ?? const []))
          if (e is Map) Map<String, dynamic>.from(e),
      ];
      var changed = false;

      for (final n in items) {
        final data = n['data'];
        if (data is! Map) continue;
        final apptId = data['appointmentId']?.toString();
        if (apptId == null || apptId.isEmpty) continue;
        final idx = upcoming.indexWhere((m) => m['id']?.toString() == apptId);
        if (idx < 0) continue;
        final appt = upcoming[idx];

        if (n['kind'] == 'appointmentConfirmed' && appt['hasQueue'] != true) {
          final rawNumber = data['queueNumber'];
          final number = rawNumber is num ? rawNumber.toInt() : 1;
          upcoming[idx] = {
            ...appt,
            'statusText': 'مؤكد',
            'statusColorValue': 0xFF27AE60,
            'hasQueue': true,
            'queueNumber': number,
            'queueText': 'دورك الحالي: رقم $number',
            'totalQueueText': 'من $number',
            'progressValue': (number - 1) / number,
          };
          // المعاد بقى محجوز: القفل المؤقت بيتحوّل لقفل ثابت بدل ما يتشال،
          // عشان محدش تاني يشوف المعاد متاح بعد التأكيد.
          holds.removeWhere((h) => h['appointmentId']?.toString() == apptId);
          final bookedPatientId =
              (appt['patientId']?.toString().trim() ?? '').isNotEmpty
                  ? appt['patientId'].toString().trim()
                  : patientKey;
          holds.add({
            'id': 'hold_$apptId',
            'appointmentId': apptId,
            'doctorName': appt['doctorName']?.toString() ?? '',
            'date': appt['dateText']?.toString() ??
                (appt['dateTimeText']?.toString() ?? '').split(' - ').first,
            'time': appt['timeText']?.toString() ?? '',
            'patientName':
                HiveService.getPatientProfile()?.fullName.trim() ?? '',
            if (bookedPatientId.isNotEmpty) 'patientId': bookedPatientId,
            'createdAt': DateTime.now().toIso8601String(),
            'expiresAt':
                DateTime.now().add(const Duration(days: 14)).toIso8601String(),
            'booked': true,
          });
          changed = true;
          // تأكيد حجز كاش من المساعد: شيل طلب قائمة الانتظار لنفس
          // الدكتور في نفس اليوم لو كان موجود (المريض بقى مؤكد).
          unawaited(removeMyWaitlistEntry(
            doctorName: appt['doctorName']?.toString() ?? '',
            date: appt['dateText']?.toString() ??
                appt['dateTimeText']?.toString().split(' - ').first ??
                '',
          ));
        } else if (n['kind'] == 'general' && data['rejected'] == true) {
          upcoming.removeAt(idx);
          // صف واحد بس في الملغاة لكل موعد: نشيل أي نسخة قديمة بنفس الـ id
          cancelled.removeWhere((c) => c['id']?.toString() == apptId);
          cancelled.insert(0, {
            'id': apptId,
            'doctorName': appt['doctorName'] ?? '',
            'specialty': appt['specialty'] ?? '',
            'dateTimeText': appt['dateTimeText'] ?? '',
            'doctorIcon': appt['doctorIcon'] ?? '👨‍⚕️',
            'statusText': 'ملغي',
            'statusType': 'cancelled',
          });
          holds.removeWhere((h) => h['appointmentId']?.toString() == apptId);
          changed = true;
        }
      }

      if (!changed) return;
      await box.put('my_upcoming_appointments', upcoming);
      await box.put('my_cancelled_appointments', cancelled);
      await box.put('slot_holds', holds);
      await pushAppointments(upcoming);
      await pushSlotHolds(holds);
    } catch (e) {
      debugPrint('SYNC applyBookingOutcomes: $e');
    }
  }

  // ───────────── الكتابة (بتتنادى من الموديلات/الكيوبتس) ─────────────

  /// حفظ طابور يوم كامل (المساعد/الدكتور بيكتبوه، الباقي بيقراه).
  /// الوجهة بتتحدد من الماب نفسها: doctorKey (وإلا 'clinic') وdate (وإلا
  /// النهارده) — فكل دكتور بيكتب دوكيومنته هو بس من غير ما يقرب من غيره.
  static Future<void> pushQueueMap(Map<String, dynamic> map) async {
    if (!_ready) return;
    try {
      final key = map['doctorKey']?.toString().trim() ?? '';
      final doctorKey = key.isEmpty ? 'clinic' : key;
      final date = map['date']?.toString().trim() ?? '';
      await _db!
          .doc(_queueDocPathFor(doctorKey, date.isEmpty ? null : date))
          .set({...map, 'doctorKey': doctorKey});
    } catch (e) {
      debugPrint('SYNC pushQueueMap: $e');
    }
  }

  /// مواعيد المريض القادمة كلها (المريض بيكتبها).
  static Future<void> pushAppointments(List items,
          {Iterable<String> removed = const []}) =>
      _upsertCollection(
        _appointmentsPath,
        items,
        extra: {'patientKey': patientKey},
        removed: removed,
      );

  /// قائمة الانتظار الذكية (المريض بيكتب بتاعته بس).
  static Future<void> pushWaitlist(List items,
          {Iterable<String> removed = const []}) =>
      _upsertCollection(
        _waitlistPath,
        items,
        extra: {'patientKey': patientKey},
        removed: removed,
      );

  /// شيل طلب المريض نفسه من قائمة الانتظار الذكية بعد ما حجزه اتأكد
  /// (بقى عنده موعد فعلي، فميفضلش ظاهر «منتظر» لنفس الدكتور في نفس اليوم).
  /// «طلب المريض» = نفس الـ uid لو الطلب متسجّل بـ patientId، وإلا نفس الاسم.
  static Future<void> removeMyWaitlistEntry({
    required String doctorName,
    required String date,
  }) async {
    if (doctorName.isEmpty || date.isEmpty) return;
    try {
      final box = HiveService.box(HiveService.appointments);
      final raw =
          List.from(box.get('smart_waitlist', defaultValue: const []) as List);
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final myName = HiveService.getPatientProfile()?.fullName.trim() ?? '';
      bool isMine(Map e) {
        final pid = e['patientId']?.toString() ?? '';
        if (pid.isNotEmpty) return pid == uid;
        return myName.isNotEmpty &&
            e['patientName']?.toString().trim() == myName;
      }

      final kept = raw
          .where((e) => !(e is Map &&
              e['doctorName'] == doctorName &&
              e['date'] == date &&
              isMine(e)))
          .toList();
      if (kept.length == raw.length) return;
      await box.put('smart_waitlist', kept);
      // بنبعت الحذف بس من غير ما نرفع [kept]: الليستة المحلية فيها طلبات
      // مرضى تانيين، ورفعها كلها بيكتب عليها patientKey بتاعي (extra في
      // _upsertCollection) فطلباتهم كانت هتظهر في قايمتي.
      await pushWaitlist(const [], removed: removedBetween(raw, kept));
    } catch (e) {
      debugPrint('SYNC removeMyWaitlistEntry: $e');
    }
  }

  /// طلبات حجز الكاش (المساعد بيكتبها بعد القبول/الرفض).
  static Future<void> pushBookingRequests(List items,
          {Iterable<String> removed = const []}) =>
      _upsertCollection(_bookingRequestsPath, items, removed: removed);

  /// مزامنة حجوزات المعاد المؤقتة (slot holds) — بتتنادى من SlotHoldModel.
  static Future<void> pushSlotHolds(List items,
          {Iterable<String> removed = const []}) =>
      _upsertCollection(_slotHoldsPath, items, removed: removed);

  /// نشر بروفايل/جدول الدكتور — جهاز الدكتور بيكتبه، والمرضى بيقروه.
  static Future<void> pushDoctors(List items) =>
      _upsertCollection(_doctorsPath, items);

  /// تحديث دوكيومنت دكتور واحد بس (دمج merge مع الموجود) من غير إعادة
  /// كتابة الكولكشن كلها من الكاش المحلي. ده اللي بيمنع ضياع بيانات باقي
  /// الدكاترة (زي صورة بروفايل اتنشرت من جهاز تاني) لما الكاش يكون قديم —
  /// _replaceCollection كانت بتمسح أي دوكيومنت مش موجود في الكاش وترجّع
  /// النسخة القديمة مكان الأحدث.
  static Future<void> upsertDoctorDoc(
      String docId, Map<String, dynamic> data) async {
    if (!_ready) return;
    try {
      if (docId.isEmpty) return;
      await _col(_doctorsPath).doc(docId).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('SYNC upsertDoctorDoc: $e');
    }
  }

  /// إشعارات دور معين (أي جهاز بيكتب إشعار لأي دور).
  static Future<void> pushNotifications(String ownerKey, List items,
          {Iterable<String> removed = const []}) =>
      _upsertCollection(
        _notificationsPath,
        items,
        extra: {'ownerKey': ownerKey},
        removed: removed,
      );

  /// الدكتور يبعت روشتة للمريض (دوكيومنت واحد لكل روشتة، set عادي مش
  /// استبدال للكولكشن عشان روشتات دكاترة تانية متتمسحش).
  static Future<void> pushPrescription(Map<String, dynamic> rx) async {
    if (!_ready) return;
    try {
      final id = rx['id']?.toString() ?? '';
      if (id.isEmpty) return;
      // الروشتة بتتقفل على حساب المريض صاحبها (patientId = uid بتاعه).
      // مفيش patientId (مريض walk-in مثلًا) ← 'patient:unknown' عشان
      // الروشتة متروحش لكل المرضى زي ما كان بيحصل قبل ربط الـ uid.
      final pid = rx['patientId']?.toString().trim() ?? '';
      await _col(_prescriptionsPath).doc(id).set({
        ...rx,
        'patientKey': pid.isNotEmpty ? 'patient:$pid' : 'patient:unknown',
      });
    } catch (e) {
      debugPrint('SYNC pushPrescription: $e');
    }
  }

  /// حفظ نتيجة جلسة كشف (التشخيص وملاحظات الزيارة والأدوية) — دوكيومنت لكل
  /// جلسة منتهية.
  static Future<void> pushConsultation(Map<String, dynamic> outcome) async {
    if (!_ready) return;
    try {
      final id = outcome['id']?.toString() ?? '';
      if (id.isEmpty) return;
      // نتيجة الجلسة متقفولة على حساب المريض صاحبها زي الروشتة بالظبط.
      final pid = outcome['patientId']?.toString().trim() ?? '';
      await _col(_consultationsPath).doc(id).set({
        ...outcome,
        'patientKey': pid.isNotEmpty ? 'patient:$pid' : 'patient:unknown',
      });
    } catch (e) {
      debugPrint('SYNC pushConsultation: $e');
    }
  }

  /// المريض ينشر سجله (بياناته المختصرة + مستنداته) عشان الدكتور يشوفها من
  /// شاشة السجلات. دمج (merge) عشان منمسحش ملاحظات الدكتور المحفوظة في نفس
  /// الدوكيومنت.
  static Future<void> pushPatientRecord({
    required Map<String, dynamic> patient,
    required List docs,
  }) async {
    if (!_ready) return;
    try {
      await _db!.doc('$_patientRecordsPath/$patientKey').set({
        'patientKey': patientKey,
        'patient': patient,
        'docs': [
          for (final d in docs)
            if (d is Map) Map<String, dynamic>.from(d),
        ],
        'updatedAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('SYNC pushPatientRecord: $e');
    }
  }

  /// الدكتور يحفظ ملاحظاته على سجل المريض (دمج، فبيانات المريض متتأثرش).
  /// forPatientKey: سجل مريض معيّن ('patient:<uid>') — من غيره بيكتب على
  /// سجل الحساب الحالي (سلوك قديم).
  static Future<void> pushPatientRecordNotes(Map<String, String> notes,
      {String? forPatientKey}) async {
    if (!_ready) return;
    try {
      await _db!
          .doc('$_patientRecordsPath/${forPatientKey ?? patientKey}')
          .set({
        'notes': notes,
        'updatedAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('SYNC pushPatientRecordNotes: $e');
    }
  }

  /// قراءة دوكيومنت دكتور منشور مرة واحدة — بيستخدمها DoctorPublishModel.pull
  /// لتحميل البروفايل والجدول عند الدخول من جهاز جديد.
  static Future<Map<String, dynamic>?> fetchDoctorDoc(String docId) async {
    if (!_ready) return null;
    try {
      final snap = await _db!.doc('$_doctorsPath/$docId').get();
      return snap.data();
    } catch (e) {
      debugPrint('SYNC fetchDoctorDoc: $e');
      return null;
    }
  }

  /// قراءة سجل مريض مرة واحدة (لو الـ listener لسه ماجابش حاجة).
  /// forPatientKey: سجل مريض معيّن ('patient:<uid>') — الدكتور بيستخدمه
  /// عشان يفتح سجل المريض اللي قدامه. من غيره بيقرا سجل الحساب الحالي.
  static Future<Map<String, dynamic>?> fetchPatientRecord(
      {String? forPatientKey}) async {
    if (!_ready) return null;
    try {
      final snap = await _db!
          .doc('$_patientRecordsPath/${forPatientKey ?? patientKey}')
          .get();
      return snap.data();
    } catch (e) {
      debugPrint('SYNC fetchPatientRecord: $e');
      return null;
    }
  }

  /// المريض يدخل طابور دكتوره في يوم موعده بعد الدفع. بيشتغل بـ transaction على
  /// أحدث نسخة من الطابور (مش النسخة المحلية) عشان ميمسحش حاجة المساعد
  /// عملها في نفس الوقت. بيرجّع رقم التذكرة، أو null لو العملية فشلت
  /// (مفيش نت مثلاً) — في الحالة دي نرجع للحساب المحلي.
  /// doctorKey + dateIso بيحددوا دوكيومنت الطابور: كل دكتور ليه طابوره
  /// في كل يوم (queue_days/<date>_<doctorKey>) والترقيم بيبدأ من 1 جواه.
  /// الافتراضي ('clinic' / النهارده) = السلوك القديم بالظبط.
  static Future<int?> enqueuePatientRemote({
    required String patientName,
    required String payment,
    required String visitType,
    required int fee,
    String doctorKey = 'clinic',
    String? dateIso,
    String? patientId,
    int? appointmentMinutes,
  }) async {
    if (!_ready) return null;
    try {
      return await _db!.runTransaction<int?>((tx) async {
        final ref = _db!.doc(_queueDocPathFor(doctorKey, dateIso));
        final snap = await tx.get(ref);
        final data = snap.data() ?? _emptyQueueMap();

        List<Map<String, dynamic>> listOf(String key) => [
              for (final e in (data[key] as List? ?? const []))
                Map<String, dynamic>.from(e as Map),
            ];

        final current = data['current'] is Map
            ? Map<String, dynamic>.from(data['current'] as Map)
            : null;
        var next = data['next'] is Map
            ? Map<String, dynamic>.from(data['next'] as Map)
            : null;
        final waiting = listOf('waiting');
        final done = listOf('done');
        final absent = listOf('absent');

        // التذكرة الجديدة بتقعد في مكانها بترتيب وقت الموعد، والأرقام
        // بتتعاد بترتيب الوقت (مش ترتيب الحجز/القبول).
        final entry = <String, dynamic>{
          'number': 0,
          '__new': true,
          'patient_name': patientName,
          'state': 'waiting',
          'payment': payment,
          'visit_type': visitType,
          'fee': fee,
          'started_at': null,
          // حساب المريض (uid) لو متاح: الروشتة ونتيجة الكشف والسجل الطبي
          // بيتقفلوا عليه، فميوصلوش لمريض تاني.
          if (patientId != null && patientId.isNotEmpty) 'patientId': patientId,
          if (appointmentMinutes != null)
            'appointment_minutes': appointmentMinutes,
        };

        var at = waiting.length;
        if (appointmentMinutes != null) {
          final i = waiting.indexWhere((e) {
            final m = (e['appointment_minutes'] as num?)?.toInt();
            return m != null && m > appointmentMinutes;
          });
          if (i >= 0) at = i;
        }
        waiting.insert(at, entry);

        // «التالي» = الأقدم وقتًا: لو مفيش تالي، أول واحد في الانتظار ياخده؛
        // ولو الجديد وقته أقدم من التالي الحالي، الجديد ياخده والتالي القديم
        // يرجع أول الانتظار.
        if (next == null && waiting.isNotEmpty) {
          next = {...waiting.removeAt(0), 'state': 'next'};
        } else if (next != null && appointmentMinutes != null) {
          final nextMinutes = (next['appointment_minutes'] as num?)?.toInt();
          if (nextMinutes == null || appointmentMinutes < nextMinutes) {
            final old = next;
            next = {...waiting.removeAt(at), 'state': 'next'};
            waiting.insert(0, {...old, 'state': 'waiting'});
          }
        }

        // إعادة ترقيم اللي لسه ما اتكشفش (التالي + الانتظار) بالوقت، بعد
        // أكبر رقم مستخدم في (جوه + اللي خلّص + الغايب).
        int numOf(Map e) => (e['number'] as num?)?.toInt() ?? 0;
        var maxUsed = 0;
        for (final e in [if (current != null) current, ...done, ...absent]) {
          final n = numOf(e);
          if (n > maxUsed) maxUsed = n;
        }
        final active = <Map<String, dynamic>>[
          if (next != null) next,
          ...waiting,
        ];
        final order = List<int>.generate(active.length, (i) => i);
        order.sort((a, b) {
          final am = (active[a]['appointment_minutes'] as num?)?.toInt();
          final bm = (active[b]['appointment_minutes'] as num?)?.toInt();
          if (am == bm) return a.compareTo(b);
          if (am == null) return 1;
          if (bm == null) return -1;
          return am.compareTo(bm);
        });
        var n = maxUsed + 1;
        final numbered = List<Map<String, dynamic>>.of(active);
        var newNumber = 0;
        for (final i in order) {
          final m = Map<String, dynamic>.from(active[i])..['number'] = n++;
          if (m['__new'] == true) {
            newNumber = numOf(m);
            m.remove('__new');
          }
          numbered[i] = m;
        }
        if (next != null) {
          next = numbered.first;
          waiting
            ..clear()
            ..addAll(numbered.sublist(1));
        } else {
          waiting
            ..clear()
            ..addAll(numbered);
        }

        tx.set(ref, {
          ...data,
          'current': current,
          'next': next,
          'waiting': waiting,
          'done': done,
          'absent': absent,
          'date': dateIso ?? _today(),
          'doctorKey': doctorKey,
        });
        return newNumber == 0 ? null : newNumber;
      });
    } catch (e) {
      debugPrint('SYNC enqueuePatientRemote: $e');
      return null;
    }
  }

  /// المريض لغى أو نقل موعده المؤكد: نشيل تذكرته من طابور النهارده.
  /// بتدور في next/waiting/absent بس (current وdone سجل اليوم، مش بيتشالوا
  /// عشان حسابات التحصيل والتاريخ يفضلوا صح). لو التذكرة كانت «التالي»، أول
  /// واحد في الانتظار ياخد مكانها تلقائيًا. الرقم + اسم المريض لازم يطابقوا
  /// عشان منشيلش تذكرة مريض تاني بالغلط. بيشتغل بـ transaction على أحدث
  /// نسخة زي enqueuePatientRemote بالظبط. بيرجّع التذكرة اللي اتشالت (نقل
  /// الموعد بياخد منها طريقة الدفع ونوع الزيارة)، أو null لو التذكرة مش
  /// موجودة أو العملية فشلت.
  static Future<Map<String, dynamic>?> removeQueueTicket({
    required int number,
    required String patientName,
    String doctorKey = 'clinic',
    String? dateIso,
    String? patientId,
  }) async {
    if (!_ready) return null;
    try {
      return await _db!.runTransaction<Map<String, dynamic>?>((tx) async {
        final ref = _db!.doc(_queueDocPathFor(doctorKey, dateIso));
        final snap = await tx.get(ref);
        if (!snap.exists) return null;
        final data = snap.data()!;

        List<Map<String, dynamic>> listOf(String key) => [
              for (final e in (data[key] as List? ?? const []))
                Map<String, dynamic>.from(e as Map),
            ];

        final pid = patientId?.trim() ?? '';
        // بعد ما الأرقام بقت بترتيب وقت الموعد، رقم المريض المخزّن على
        // موعده ممكن يبقى قديم. فبنقبل مطابقة الحساب كمان لو الرقم مش لاقي
        // تذكرته.
        bool matches(Map<String, dynamic> e) =>
            ((e['number'] as num?)?.toInt() == number &&
                e['patient_name']?.toString().trim() == patientName.trim()) ||
            (pid.isNotEmpty && e['patientId']?.toString().trim() == pid);

        var next = data['next'] is Map
            ? Map<String, dynamic>.from(data['next'] as Map)
            : null;
        final waiting = listOf('waiting');
        final absent = listOf('absent');

        Map<String, dynamic>? removed;
        if (next != null && matches(next)) {
          removed = next;
          // «التالي» اتشال: أول واحد في الانتظار يطلع مكانه
          next = waiting.isNotEmpty
              ? {...waiting.removeAt(0), 'state': 'next'}
              : null;
        } else {
          final wi = waiting.indexWhere(matches);
          if (wi != -1) {
            removed = waiting.removeAt(wi);
          } else {
            final ai = absent.indexWhere(matches);
            if (ai != -1) removed = absent.removeAt(ai);
          }
        }
        if (removed == null) return null; // التذكرة مش في الطابور أصلًا

        tx.set(ref, {
          ...data,
          'next': next,
          'waiting': waiting,
          'absent': absent,
          'doctorKey': doctorKey,
        });
        return removed;
      });
    } catch (e) {
      debugPrint('SYNC removeQueueTicket: $e');
      return null;
    }
  }

  /// روشتة وصلت من Firestore: نحفظها كاملة في box الروشتات، ونضيفها كمستند
  /// في سجل المريض الطبي (شاشة سجلات المريض) لو مش موجودة.
  static Future<void> _receivePrescriptions(
      List<Map<String, dynamic>> items) async {
    try {
      final box = HiveService.box(HiveService.prescriptions);
      for (final rx in items) {
        final id = rx['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final pid = rx['patientId']?.toString() ?? patientKey;
        _putIfChanged(box, 'rx:$id', rx);
        final idxKey = 'index:$pid';
        final ids = List<String>.from((box.get(idxKey) as List?) ?? const []);
        if (!ids.contains(id)) {
          ids.insert(0, id);
          await box.put(idxKey, ids);
        }

        // تظهر في شاشة «السجلات الطبية» عند المريض كمستند روشتة.
        // بنضيف مستند واحد بس، مش بنكتب القائمة كلها: لو القائمة لسه مش
        // متكوّنة (أول تشغيل / بعد مسح داتا المريض) بنسيبها لشاشة السجلات
        // تضمّها مع الباقي، بدل ما نكتب [روشتة] ونمسح باقي المستندات.
        final doctorName = rx['doctorName']?.toString() ?? '';
        final sentAt =
            DateTime.tryParse(rx['sentAt']?.toString() ?? '') ?? DateTime.now();
        await HiveService.mergeMedicalRecord(
          MedicalRecordModel(
            id: 'rx-$id',
            title: 'روشتة من $doctorName',
            category: RecordCategory.prescriptions,
            fileType: RecordFileType.pdf,
            date: sentAt,
          ),
        );
      }
    } catch (e) {
      debugPrint('SYNC receivePrescriptions: $e');
    }
  }

  /// سجل المريض المشترك اتحدث على Firestore: نكتبه في Hive بنفس المفاتيح
  /// اللي شاشة سجلات الدكتور بتقراها.
  static void _receivePatientRecord(Map<String, dynamic> data) {
    try {
      final box = HiveService.box(HiveService.medicalRecords);
      final pid = data['patientKey']?.toString() ?? patientKey;
      final brief = data['patient'];
      if (brief is Map) {
        _putIfChanged(box, 'patient:$pid', Map<String, dynamic>.from(brief));
      }
      final docs = data['docs'];
      if (docs is List) {
        _putIfChanged(box, 'patient_docs_remote:$pid', [
          for (final e in docs)
            if (e is Map) Map<String, dynamic>.from(e),
        ]);
      }
      final notes = data['notes'];
      if (notes is Map) {
        _putIfChanged(
            box, 'notes_remote:$pid', Map<String, dynamic>.from(notes));
      }
    } catch (e) {
      debugPrint('SYNC receivePatientRecord: $e');
    }
  }

  /// طابور فاضي لليوم ده (أول تشغيل قبل ما حد يحجز).
  static Map<String, dynamic> emptyQueueMap() => _emptyQueueMap();

  /// إجمالي تحصيل الأسبوع ده (من الإثنين): كاش المرضى اللي دخلوا العيادة
  /// + الأونلاين المدفوع، من طوابير الأيام على Firestore.
  /// بيرجّع null لو مفيش نت أو Firestore مش متفعل.
  /// لو doctorKey اتمرر بيحسب طوابير الدكتور ده بس (دوكيومنتاته بتحمل
  /// doctorKey بتاعه)؛ وإلا بيحسب كل الطوابير زي زمان.
  static Future<int?> weekCashTotal({String? doctorKey}) async {
    if (!_ready) return null;
    try {
      final now = DateTime.now();
      final monday = now.subtract(Duration(days: now.weekday - 1));
      final from = monday.toIso8601String().substring(0, 10);
      final snap = await _col('clinics/$clinicId/queue_days')
          .where('date', isGreaterThanOrEqualTo: from)
          .get();
      var total = 0;
      for (final doc in snap.docs) {
        final d = doc.data();
        if (doctorKey != null &&
            (d['doctorKey']?.toString() ?? 'clinic') != doctorKey) {
          continue;
        }
        // الكاش بعد دخول المريض (جوه أو خلّص)، والأونلاين من لحظة الحجز
        // (أي تذكرة أونلاين في اليوم فلوسها اتدفعت).
        final entered = [
          if (d['current'] is Map) d['current'] as Map,
          ...((d['done'] as List?) ?? const []).whereType<Map>(),
        ];
        for (final e in entered) {
          if (e['payment'] == 'cash') {
            total += (e['fee'] as num?)?.toInt() ?? 0;
          }
        }
        final all = [
          if (d['current'] is Map) d['current'] as Map,
          if (d['next'] is Map) d['next'] as Map,
          ...((d['waiting'] as List?) ?? const []).whereType<Map>(),
          ...((d['done'] as List?) ?? const []).whereType<Map>(),
          ...((d['absent'] as List?) ?? const []).whereType<Map>(),
        ];
        for (final e in all) {
          if (e['payment'] == 'online') {
            total += (e['fee'] as num?)?.toInt() ?? 0;
          }
        }
      }
      return total;
    } catch (e) {
      debugPrint('SYNC weekCashTotal: $e');
      return null;
    }
  }

  static Map<String, dynamic> _emptyQueueMap() => {
        'clinic_open': true,
        'capacity': 20,
        'smart_waitlist': 0,
        'current': null,
        'next': null,
        'waiting': <Map<String, dynamic>>[],
        'done': <Map<String, dynamic>>[],
        'absent': <Map<String, dynamic>>[],
        'date': _today(),
      };

  // ───────────── داخلي ─────────────

  /// ids الدوكيومنتات اللي اتشالت بين قايمتين (before ← after). الكولرز
  /// بتحسبها من نسخة Hive قبل التعديل وتبعتها كـ removed.
  static List<String> removedBetween(List before, List after) {
    final kept = {
      for (final e in after)
        if (e is Map) e['id']?.toString() ?? '',
    };
    return [
      for (final e in before)
        if (e is Map &&
            (e['id']?.toString() ?? '').isNotEmpty &&
            !kept.contains(e['id'].toString()))
          e['id'].toString(),
    ];
  }

  /// كتابة دوكيومنت لكل عنصر (upsert) من غير مسح أي دوكيومنت مش في قايمة
  /// الجهاز. الحذف بيحصل بس للـ ids اللي الكولر بلّغ إنها اتشالت فعلاً
  /// ([removed]). كده كاش قديم على جهاز مبيمسحش بيانات جهاز تاني ولا بيرجّع
  /// قايمة قديمة مكان الأحدث (كان بيحصل مع _replaceCollection).
  static Future<void> _upsertCollection(
    String path,
    List items, {
    Map<String, dynamic> extra = const {},
    Iterable<String> removed = const [],
  }) async {
    if (!_ready) return;
    try {
      final col = _col(path);
      final ops = <void Function(WriteBatch)>[];
      final written = <String>{};
      var i = 0;
      for (final raw in items) {
        if (raw is! Map) continue;
        final m = Map<String, dynamic>.from(raw);
        final id = m['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        written.add(id);
        final order = i++;
        ops.add((b) => b.set(col.doc(id), {...m, ...extra, 'order': order}));
      }
      for (final id in removed) {
        if (id.isEmpty || written.contains(id)) continue;
        ops.add((b) => b.delete(col.doc(id)));
      }
      // حد الـ batch الواحد 500 عملية
      for (var s = 0; s < ops.length; s += 400) {
        final batch = _db!.batch();
        for (final op in ops.skip(s).take(400)) {
          op(batch);
        }
        await batch.commit();
      }
    } catch (e) {
      debugPrint('SYNC upsertCollection($path): $e');
    }
  }

  static int _orderOf(Map<String, dynamic> m) =>
      (m['order'] as num?)?.toInt() ?? 0;

  /// يكتب في Hive بس لو القيمة اتغيرت فعلاً، عشان منعملش loop مع الـ watch.
  static void _putIfChanged(Box box, String key, Object? value) {
    final current = box.get(key);
    if (jsonEncode(current) == jsonEncode(value)) return;
    box.put(key, value);
  }
}

/// شبكة أمان بداية اليوم: لما التطبيق يرجع من الخلفية بنتأكد إن يوم الطوابير
/// اتغير ونعيد ربط الاشتراك لو اتغير (لو مؤقت منتصف الليل ماجاش والجهاز كان
/// نايم).
class _QueueDayLifecycleWatcher with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ClinicSyncService._reArmIfDayChanged();
    }
  }
}
