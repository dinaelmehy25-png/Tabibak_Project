import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../storage/hive_service.dart';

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

  /// مفتاح المريض الحالي. مؤقتًا ثابت زي باقي التطبيق لحد ما الـ auth يتربط.
  static const patientKey = 'patient:me';

  static const _ownerKeys = ['doctor:me', 'assistant:me', 'patient:me'];

  static FirebaseFirestore? _db;
  static final List<StreamSubscription<dynamic>> _subs = [];
  static bool _started = false;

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

  static String _today() => DateTime.now().toIso8601String().substring(0, 10);

  // ───────────── مسارات Firestore ─────────────
  // clinics/main/queue_days/2026-11-28   → طابور يوم واحد (دوكيومنت لكل يوم)
  // clinics/main/appointments/{id}       → مواعيد المريض القادمة
  // clinics/main/smart_waitlist/{id}     → قائمة الانتظار الذكية
  // clinics/main/booking_requests/{id}   → طلبات حجز الكاش (للمساعد)
  // clinics/main/slot_holds/{id}         → حجز المعاد المؤقت (10 دقائق)
  // clinics/main/doctors/{id}            → الدكاترة المنشورين (بروفايل + جدول)
  // clinics/main/notifications/{id}      → إشعارات كل الأدوار (حقل ownerKey)

  static String get _queueDocPath => 'clinics/$clinicId/queue_days/${_today()}';
  static String get _appointmentsPath => 'clinics/$clinicId/appointments';
  static String get _waitlistPath => 'clinics/$clinicId/smart_waitlist';
  static String get _bookingRequestsPath =>
      'clinics/$clinicId/booking_requests';
  static String get _slotHoldsPath => 'clinics/$clinicId/slot_holds';
  static String get _doctorsPath => 'clinics/$clinicId/doctors';
  static String get _notificationsPath => 'clinics/$clinicId/notifications';

  // ───────────── التشغيل (ينادي مرة واحدة من main) ─────────────

  /// يبدأ الاستماع على Firestore ويملا Hive بأي تغيير جاي من جهاز تاني.
  /// بينادي مرة واحدة بعد Firebase.initializeApp. لو Firestore مش متفعل
  /// في الكونسول هيسكت والتطبيق يشتغل محلي عادي.
  static Future<void> start() async {
    if (_started || !_ready) return;
    _started = true;

    // طابور النهارده
    _subs.add(_db!.doc(_queueDocPath).snapshots().listen((snap) {
      final data = snap.data();
      if (data == null) return;
      _putIfChanged(HiveService.box(HiveService.queue), 'today', data);
    }, onError: (Object e) => debugPrint('SYNC queue: $e')));

    // مواعيد المريض القادمة (اللي بتخص الجهاز ده بس)
    _subs.add(_col(_appointmentsPath)
        .where('patientKey', isEqualTo: patientKey)
        .snapshots()
        .listen((snap) {
      final items = [for (final d in snap.docs) d.data()]
        ..sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
      _putIfChanged(HiveService.box(HiveService.appointments),
          'my_upcoming_appointments', items);
    }, onError: (Object e) => debugPrint('SYNC appointments: $e')));

    // قائمة الانتظار الذكية: المساعد يشوف الكل، المريض يشوف بتاعه
    _subs.add(_col(_waitlistPath).snapshots().listen((snap) {
      final all = [for (final d in snap.docs) d.data()]
        ..sort((a, b) => _orderOf(a).compareTo(_orderOf(b)));
      final box = HiveService.box(HiveService.appointments);
      _putIfChanged(box, 'smart_waitlist', [
        for (final m in all)
          {
            'patientName': m['patientName'],
            'doctorName': m['doctorName'],
            'date': m['requestedDate'] ?? m['date'],
            'consultationType': m['consultationType'],
            'joinedAt': m['joinedAt'],
          },
      ]);
      _putIfChanged(box, 'my_active_queues', [
        for (final m in all)
          if (m['patientKey'] == patientKey) m,
      ]);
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
        final idx =
            upcoming.indexWhere((m) => m['id']?.toString() == apptId);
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
          holds.removeWhere((h) => h['appointmentId']?.toString() == apptId);
          changed = true;
        } else if (n['kind'] == 'general' && data['rejected'] == true) {
          upcoming.removeAt(idx);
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

  /// حفظ طابور النهارده كله (المساعد بيكتبه، الباقي بيقراه).
  static Future<void> pushQueueMap(Map<String, dynamic> map) async {
    if (!_ready) return;
    try {
      await _db!.doc(_queueDocPath).set(map);
    } catch (e) {
      debugPrint('SYNC pushQueueMap: $e');
    }
  }

  /// مواعيد المريض القادمة كلها (المريض بيكتبها).
  static Future<void> pushAppointments(List items) => _replaceCollection(
        _appointmentsPath,
        items,
        extra: const {'patientKey': patientKey},
        scopedToPatient: true,
      );

  /// قائمة الانتظار الذكية (المريض بيكتب بتاعته بس).
  static Future<void> pushWaitlist(List items) => _replaceCollection(
        _waitlistPath,
        items,
        extra: const {'patientKey': patientKey},
        scopedToPatient: true,
      );

  /// طلبات حجز الكاش (المساعد بيكتبها بعد القبول/الرفض).
  static Future<void> pushBookingRequests(List items) =>
      _replaceCollection(_bookingRequestsPath, items);

  /// مزامنة حجوزات المعاد المؤقتة (slot holds) — بتتنادى من SlotHoldModel.
  static Future<void> pushSlotHolds(List items) =>
      _replaceCollection(_slotHoldsPath, items);

  /// نشر بروفايل/جدول الدكتور — جهاز الدكتور بيكتبه، والمرضى بيقروه.
  static Future<void> pushDoctors(List items) =>
      _replaceCollection(_doctorsPath, items);

  /// إشعارات دور معين (أي جهاز بيكتب إشعار لأي دور).
  static Future<void> pushNotifications(String ownerKey, List items) =>
      _replaceCollection(
        _notificationsPath,
        items,
        extra: {'ownerKey': ownerKey},
        scopedOwner: ownerKey,
      );

  /// المريض يدخل طابور النهارده بعد الدفع. بيشتغل بـ transaction على
  /// أحدث نسخة من الطابور (مش النسخة المحلية) عشان ميمسحش حاجة المساعد
  /// عملها في نفس الوقت. بيرجّع رقم التذكرة، أو null لو العملية فشلت
  /// (مفيش نت مثلاً) — في الحالة دي نرجع للحساب المحلي.
  static Future<int?> enqueuePatientRemote({
    required String patientName,
    required String payment,
    required String visitType,
    required int fee,
  }) async {
    if (!_ready) return null;
    try {
      return await _db!.runTransaction<int?>((tx) async {
        final ref = _db!.doc(_queueDocPath);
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

        // رقم التذكرة الجديد = أكبر رقم في اليوم + 1
        var maxNumber = 0;
        for (final e in [
          if (current != null) current,
          if (next != null) next,
          ...waiting,
          ...done,
          ...absent,
        ]) {
          final n = (e['number'] as num?)?.toInt() ?? 0;
          if (n > maxNumber) maxNumber = n;
        }
        final number = maxNumber + 1;

        waiting.add({
          'number': number,
          'patient_name': patientName,
          'state': 'waiting',
          'payment': payment,
          'visit_type': visitType,
          'fee': fee,
          'started_at': null,
        });

        // لو مفيش «تالي»، أول واحد في الانتظار ياخد مكانه
        if (next == null && waiting.isNotEmpty) {
          next = {...waiting.removeAt(0), 'state': 'next'};
        }

        tx.set(ref, {
          ...data,
          'current': current,
          'next': next,
          'waiting': waiting,
          'done': done,
          'absent': absent,
          'date': _today(),
        });
        return number;
      });
    } catch (e) {
      debugPrint('SYNC enqueuePatientRemote: $e');
      return null;
    }
  }

  /// طابور فاضي لليوم ده (أول تشغيل قبل ما حد يحجز).
  static Map<String, dynamic> emptyQueueMap() => _emptyQueueMap();

  /// إجمالي تحصيل الأسبوع ده (من الإثنين): كاش المرضى اللي دخلوا العيادة
  /// + الأونلاين المدفوع، من طوابير الأيام على Firestore.
  /// بيرجّع null لو مفيش نت أو Firestore مش متفعل.
  static Future<int?> weekCashTotal() async {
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

  /// يستبدل محتوى collection بقايمة جديدة (set للموجود وdelete للي اتشال).
  /// [scopedToPatient] يمسح بس دوكيومنتس المريض الحالي، و[scopedOwner]
  /// يمسح بس إشعارات الدور المعني، عشان ميمسحش داتا حد تاني.
  static Future<void> _replaceCollection(
    String path,
    List items, {
    Map<String, dynamic> extra = const {},
    bool scopedToPatient = false,
    String? scopedOwner,
  }) async {
    if (!_ready) return;
    try {
      final col = _col(path);
      Query<Map<String, dynamic>> q = col;
      if (scopedToPatient) {
        q = q.where('patientKey', isEqualTo: patientKey);
      } else if (scopedOwner != null) {
        q = q.where('ownerKey', isEqualTo: scopedOwner);
      }
      final existing = await q.get();

      final keep = <String>{};
      final batch = _db!.batch();
      var i = 0;
      for (final raw in items) {
        if (raw is! Map) continue;
        final m = Map<String, dynamic>.from(raw);
        final id = m['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        keep.add(id);
        batch.set(col.doc(id), {...m, ...extra, 'order': i});
        i++;
      }
      for (final doc in existing.docs) {
        if (!keep.contains(doc.id)) batch.delete(col.doc(doc.id));
      }
      await batch.commit();
    } catch (e) {
      debugPrint('SYNC replaceCollection($path): $e');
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
