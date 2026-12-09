 import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/services/clinic_sync_service.dart';
import '../../../core/storage/hive_service.dart';
import '../../patient/models/slot_hold_model.dart';
import '../models/notification_model.dart';
import '../../../core/localization/locale_cubit.dart';

part 'notifications_state.dart';

/// ONE cubit for the notifications of every role (doctor, assistant, patient).
///
/// [ownerKey] decides whose list it is: "doctor:me", "assistant:me", "patient:me".
/// Data lives in Firestore; Hive is the local cache it syncs into
/// (box `HiveService.notifications`, key `list:<ownerKey>`), so a notification
/// written on another device shows up here by itself.
///
///   NotificationsCubit()..load('doctor:me')      // doctor screen
///   NotificationsCubit()..load('assistant:me')   // assistant screen
///   NotificationsCubit()..load('patient:me')     // patient screen
///
/// The cubit LISTENS to that Hive key, so anything that writes a notification
/// (the push service, another screen) shows up on an open screen by itself.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit() : super(const NotificationsState());

  String _ownerKey = '';
  StreamSubscription<BoxEvent>? _sub;

  // ── Static helpers (usable without a cubit) ─────────────────────────────
  static Box get _box => HiveService.box(HiveService.notifications);
  static String _key(String ownerKey) => 'list:$ownerKey';

  /// قراءة خام من غير فلترة (للمنطق الداخلي زي سلسلة عروض قائمة الانتظار).
  static List<NotificationModel> _readAll(String ownerKey) {
    final raw = _box.get(_key(ownerKey));
    if (raw is! List) return [];
    return raw
        .map((e) =>
            NotificationModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static List<NotificationModel> read(String ownerKey) =>
      _readAll(ownerKey).where(_visibleHere).toList();

  /// فلتر العرض على الجهاز ده: إشعار «موعد متاح» المخصص باسم مريض يظهر على
  /// جهاز نفس المريض بس (كل الأجهزة بتستلم نفس قائمة patient:me)، والعرض
  /// المنتهي من غير تأكيد مبيظهرش. باقي الأنواع والكروت العامة (بدون اسم)
  /// تظهر للكل زي ما هي.
  static bool _visibleHere(NotificationModel n) {
    if (n.kind == NotificationKind.slotAvailable) {
      // التخصيص بالـ uid (حساب Firebase Auth) أولًا؛ اسم البروفايل فالباك
      // للعروض اللي اتبعتت قبل ربط الـ auth ومفيهاش patientId
      final targetId = n.data['patientId']?.toString().trim() ?? '';
      if (targetId.isNotEmpty) {
        final myId = FirebaseAuth.instance.currentUser?.uid ?? '';
        if (myId.isEmpty || myId != targetId) return false;
      } else {
        final target = n.data['patientName']?.toString().trim() ?? '';
        if (target.isNotEmpty) {
          final me = HiveService.getPatientProfile()?.fullName.trim() ?? '';
          if (me.isEmpty || me != target) return false;
        }
      }
      if (!n.isDone) {
        final exp = DateTime.tryParse(n.data['expiresAt']?.toString() ?? '');
        if (exp != null && !exp.isAfter(DateTime.now())) return false;
      }
    }
    return true;
  }

  /// Writes locally (Hive cache) and pushes the same list to Firestore so
  /// the recipient's device gets it even if the app is running elsewhere.
  static Future<void> _write(
      String ownerKey, List<NotificationModel> items) async {
    final maps = items.map((n) => n.toMap()).toList();
    final before = _box.get(_key(ownerKey));
    await _box.put(_key(ownerKey), maps);
    await ClinicSyncService.pushNotifications(ownerKey, maps,
        removed: ClinicSyncService.removedBetween(
            before is List ? before : const [], maps));
  }

  /// Add a new notification (ignored if the id already exists).
  /// Used by the push service, and by other features to notify a user:
  ///   NotificationsCubit.addTo('patient:me', NotificationModel(...));
  static Future<void> addTo(String ownerKey, NotificationModel item) async {
    final items = read(ownerKey);
    if (items.any((n) => n.id == item.id)) return;
    items.insert(0, item);
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _write(ownerKey, items);
  }

  /// يشيل تنبيه بالـ id (مثلاً لما طلب حجز يتلغي، كارت «طلب حجز جديد»
  /// القديم ميفضلش معلّق عند المساعدة كأنه لسه بانتظار التأكيد).
  static Future<void> removeById(String ownerKey, String id) async {
    final items = read(ownerKey);
    final before = items.length;
    items.removeWhere((n) => n.id == id);
    if (items.length == before) return;
    await _write(ownerKey, items);
  }

  // ── عروض المواعيد المتاحة لقائمة الانتظار الذكية ──

  /// مدة عرض المعاد على الواحد في قائمة الانتظار قبل ما ينتقل للي بعده.
  static const int offerMinutes = 10;

  /// يقدّم المعاد الفاضي لأول واحد لسه مستني في قائمة الانتظار الذكية لنفس
  /// الدكتور واليوم (بترتيب الانضمام)، مع قفل المعاد له [offerMinutes] دقيقة
  /// على كل الأجهزة. الإشعار مخصص باسمه فبيظهر على جهازه بس (فلتر العرض في
  /// [read]). لو مأكدش في المدة، المعاد يتفتح والعرض ينتقل للي بعده تلقائيًا.
  /// [skipPatient]: المريض اللي لغى/نقل الموعد — منعرضش عليه المعاد اللي
  /// سيبه بنفسه.
  static Future<void> offerSlotToNextWaiter({
    required String doctorName,
    required String date,
    required String time,
    String? skipPatient,
    Set<String> skipNames = const {},
  }) async {
    try {
      final now = DateTime.now();
      // العروض بقت متقفولة على حساب كل مريض (patient:<uid>)، فالجهاز بيشوف
      // عروض الحساب اللي عليه بس. فحص التكرار هنا بيشتغل على قناة الحساب.
      final all = _readAll(ClinicSyncService.patientKey);

      // فيه عرض شغال لنفس المعاد؟ متبعتش عرض تاني
      final activeOffer = all.any((n) =>
          n.kind == NotificationKind.slotAvailable &&
          !n.isDone &&
          n.data['doctorName'] == doctorName &&
          n.data['date'] == date &&
          n.data['time'] == time &&
          (DateTime.tryParse(n.data['expiresAt']?.toString() ?? '')
                  ?.isAfter(now) ==
              true));
      if (activeOffer) return;

      // قفل عرض ساري لنفس المعاد على أي جهاز؟ يبقى فيه سلسلة شغالة خلاص
      // ومش منبعت عرض تاني (ده الحاجز اللي بيمنع جهازين يبعتوا عرضين لنفس
      // المعاد في نفس اللحظة، لأن الأقفال متزامنة على كل الأجهزة).
      final holdOffer = SlotHoldModel.activeHolds().any((h) =>
          h['appointmentId']?.toString().startsWith('offer-') == true &&
          h['doctorName'] == doctorName &&
          h['date'] == date &&
          h['time'] == time);
      if (holdOffer) return;

      // جهاز تاني بعت عرض لنفس المعاد من لحظات؟ متكررش — أجهزة كتير
      // بتفحص العروض المنتهية في نفس الوقت (الهوم بتاع المساعد كل دقيقة
      // + فتح تطبيق المريض)، والعرض الجديد بيتزامن بينهم عن طريق Firestore
      final justOffered = all.any((n) =>
          n.kind == NotificationKind.slotAvailable &&
          !n.isDone &&
          n.data['doctorName'] == doctorName &&
          n.data['date'] == date &&
          n.data['time'] == time &&
          now.difference(n.createdAt).inMinutes < 2);
      if (justOffered) return;

      // مين خد فرصته على المعاد ده قبل كده (حتى لو العرض خلص من غير تأكيد)
      final offeredBefore = <String>{
        for (final n in all)
          if (n.kind == NotificationKind.slotAvailable &&
              n.data['doctorName'] == doctorName &&
              n.data['date'] == date &&
              n.data['time'] == time)
            n.data['patientName']?.toString().trim() ?? '',
      };

      // الإشعارات دي متخزنة على قناة المريض اللي جاله العرض بس، فجهاز تاني
      // (جهاز المساعد) مش شايفها. سجل السلسلة كله متخزن في قفل العرض نفسه
      // (slot_holds) اللي بيتزامن مع كل الأجهزة، فبنضمه للاستبعاد هنا.
      for (final h in SlotHoldModel.offersFor(
          doctorName: doctorName, date: date, time: time)) {
        final chainName = h['patientName']?.toString().trim() ?? '';
        if (chainName.isNotEmpty) offeredBefore.add(chainName);
        final prev = h['offeredBefore'];
        if (prev is List) {
          for (final p in prev) {
            final pn = p?.toString().trim() ?? '';
            if (pn.isNotEmpty) offeredBefore.add(pn);
          }
        }
      }
      for (final s in skipNames) {
        final sn = s.trim();
        if (sn.isNotEmpty) offeredBefore.add(sn);
      }

      // أول واحد مستني (بترتيب الانضمام) ماخدش فرصته لسه
      final raw = HiveService.box(HiveService.appointments)
          .get('smart_waitlist', defaultValue: const []);
      final waiters = [
        for (final e in List.from(raw as List))
          if (e is Map && e['doctorName'] == doctorName && e['date'] == date)
            Map<String, dynamic>.from(e),
      ]..sort((a, b) => (a['joinedAt']?.toString() ?? '')
          .compareTo(b['joinedAt']?.toString() ?? ''));

      String? chosen;
      String? chosenId;
      for (final w in waiters) {
        final name = w['patientName']?.toString().trim() ?? '';
        if (name.isEmpty) continue;
        if (name == skipPatient?.trim()) continue;
        if (offeredBefore.contains(name)) continue;
        chosen = name;
        final pid = w['patientId']?.toString().trim() ?? '';
        chosenId = pid.isEmpty ? null : pid;
        break;
      }
      if (chosen == null) return; // مفيش حد مستني المعاد ده

      final offerId = 'offer-${now.millisecondsSinceEpoch}';
      final expires = now.add(const Duration(minutes: offerMinutes));

      // اقفل المعاد لصاحب العرض على كل الأجهزة طول مدة العرض
      await SlotHoldModel.holdSlot(
        appointmentId: offerId,
        doctorName: doctorName,
        date: date,
        time: time,
        patientName: chosen,
        patientId: chosenId,
        minutes: offerMinutes,
        // سجل السلسلة على القفل نفسه: مين صاحب العرض ده، وكل اللي
        // اتقدمتلهم قبله — أي جهاز يكمّل السلسلة من غير ما يعيد العرض لنفس حد
        extra: {
          'offeredTo': chosen,
          'offeredBefore': [...offeredBefore, chosen],
        },
      );

      await addTo(
        // العرض بيتبعت على قناة المريض صاحب الدور بالظبط (uid) — مفيش
        // مريض تاني يشوفه. المنتظرين القدامى من غير uid ← القناة القديمة.
        chosenId != null ? 'patient:$chosenId' : 'patient:me',
        NotificationModel(
          id: offerId,
          kind: NotificationKind.slotAvailable,
          title: 'أتيح موعد جديد الآن!',
          body: 'أصبح موعد متاحًا عند $doctorName يوم $date الساعة $time. '
              'احجزه قبل انتهاء المهلة ($offerMinutes دقائق).',
          highlights: [doctorName, date, time],
          createdAt: now,
          urgent: true,
          actionLabel: 'تأكيد الحجز الآن',
          doneTitle: 'تم تأكيد حجزك',
          doneBody: 'ستصلك رسالة بتفاصيل الموعد الجديد.',
          doneMessage: 'تم تأكيد حجزك',
          data: {
            'offerId': offerId,
            'patientName': chosen,
            // حساب صاحب العرض (uid) لما يكون متاح: الإشعار يظهر على جهازه
            // بس حتى لو فيه مريض تاني بنفس الاسم
            if (chosenId != null) 'patientId': chosenId,
            'doctorName': doctorName,
            'date': date,
            'time': time,
            'expiresAt': expires.toIso8601String(),
          },
        ),
      );

      // مفيش مؤقت على جهاز معين: وقت الانتهاء متخزن في الإشعار (وفي قفل
      // المعاد) وبيتزامن على Firestore، والفحص الدوري في هوم المساعد
      // (كل دقيقة) وفتح تطبيق المريض بيحرّكوا السلسلة للي بعده
    } catch (_) {}
  }

  /// انتهاء مهلة العرض من غير تأكيد: تحرير المعاد ونقل العرض للي بعده.
  static Future<void> _expireOffer(String offerId) async {
    try {
      final matches =
          _readAll(ClinicSyncService.patientKey).where((x) => x.id == offerId);
      if (matches.isEmpty) return;
      final n = matches.first;
      if (n.isDone) return; // المريض أكد الحجز خلال المهلة
      final doctorName = n.data['doctorName']?.toString() ?? '';
      final date = n.data['date']?.toString() ?? '';
      final time = n.data['time']?.toString() ?? '';
      // سجل السلسلة من قفل العرض قبل تحريره (بعد التحرير مفيش سجل)
      final chain = <String>{
        for (final h in SlotHoldModel.offersFor(
            doctorName: doctorName, date: date, time: time)) ...{
          h['patientName']?.toString().trim() ?? '',
          if (h['offeredBefore'] is List)
            for (final p in h['offeredBefore'] as List)
              p?.toString().trim() ?? '',
        },
      };
      await SlotHoldModel.releaseHold(offerId);
      await offerSlotToNextWaiter(
        doctorName: doctorName,
        date: date,
        time: time,
        skipNames: chain,
      );
    } catch (_) {}
  }

  /// المريض رفض العرض: القفل يتحرر فورًا والعرض ينتقل للي بعده في القائمة
  /// على طول، من غير ما نستنى مهلة العرض (10 دقايق).
  static Future<void> declineSlotOffer(
    String offerId, {
    String doctorName = '',
    String date = '',
    String time = '',
    String patientName = '',
  }) async {
    try {
      // القفل الساري بيحمل بيانات المعاد وسجل السلسلة (مين اتقدمتلهم قبله)
      final hold = SlotHoldModel.activeHolds().firstWhere(
          (h) => h['appointmentId']?.toString() == offerId,
          orElse: () => const <String, dynamic>{});
      final doc = doctorName.isNotEmpty
          ? doctorName
          : hold['doctorName']?.toString() ?? '';
      final day = date.isNotEmpty ? date : hold['date']?.toString() ?? '';
      final slot = time.isNotEmpty ? time : hold['time']?.toString() ?? '';
      final who = patientName.isNotEmpty
          ? patientName.trim()
          : hold['patientName']?.toString().trim() ?? '';
      final chain = <String>{
        if (who.isNotEmpty) who,
        if (hold['offeredBefore'] is List)
          for (final p in hold['offeredBefore'] as List)
            p?.toString().trim() ?? '',
      };
      // تحرير القفل الأول: العرض الجديد محتاج المعاد يبقى مفتوح
      await SlotHoldModel.releaseHold(offerId);
      if (doc.isEmpty || day.isEmpty || slot.isEmpty) return;
      await offerSlotToNextWaiter(
        doctorName: doc,
        date: day,
        time: slot,
        skipPatient: who,
        skipNames: chain,
      );
    } catch (_) {}
  }

  /// فحص العروض المنتهية: أي عرض خلّص وقته من غير تأكيد يتحرر وينتقل
  /// للي بعده في القائمة. وقت الانتهاء متخزن في الإشعار نفسه وبيتزامن على
  /// Firestore، فأي جهاز مفتوح يقدر يحرّك السلسلة: هوم المساعد بتندهه كل
  /// دقيقة وعند الفتح، وهوم المريض عند فتح التطبيق (كده المريض اللي دوره
  /// جه بيستلم العرض من جهازه حتى لو المساعد قافل).
  static Future<void> resumeExpiredOffers() async {
    try {
      final now = DateTime.now();
      // كل جهاز بيحرّك عروض الحساب اللي عليه: عرض المريض بينتهي ويتقدّم
      // للي بعده من جهاز المريض نفسه (هوم المريض بينادي الدالة عند الفتح).
      for (final n in _readAll(ClinicSyncService.patientKey)) {
        if (n.kind != NotificationKind.slotAvailable || n.isDone) continue;
        final exp = DateTime.tryParse(n.data['expiresAt']?.toString() ?? '');
        if (exp == null || exp.isAfter(now)) continue;
        await _expireOffer(n.id);
      }
      // نفس الفحص من ناحية الأقفال: عرض قفله وقت انتهى ومحدش أكد بيتحرر
      // والعرض ينتقل للي بعده — من أي جهاز. ده اللي بيخلي جهاز المساعد
      // يكمّل السلسلة: إشعارات المريض مش عنده، لكن الأقفال متزامنة عنده.
      for (final h in SlotHoldModel.expiredOffers()) {
        final doctorName = h['doctorName']?.toString() ?? '';
        final date = h['date']?.toString() ?? '';
        final time = h['time']?.toString() ?? '';
        if (doctorName.isEmpty || date.isEmpty || time.isEmpty) continue;
        final patientName = h['patientName']?.toString().trim() ?? '';
        final chain = <String>{
          if (patientName.isNotEmpty) patientName,
          if (h['offeredBefore'] is List)
            for (final p in h['offeredBefore'] as List)
              p?.toString().trim() ?? '',
        };
        await SlotHoldModel.releaseHold(h['appointmentId']?.toString() ?? '');
        await offerSlotToNextWaiter(
          doctorName: doctorName,
          date: date,
          time: time,
          skipPatient: patientName,
          skipNames: chain,
        );
      }
    } catch (_) {}
  }

  /// For the bell badge of the dashboards / home screens.
  static int unreadCountOf(String ownerKey) =>
      read(ownerKey).where((n) => !n.isRead).length;

  // ── Load ────────────────────────────────────────────────────────────────
  Future<void> load(String ownerKey) async {
    _ownerKey = ownerKey;
    emit(state.copyWith(status: NotificationsStatus.loading));
    try {
      emit(state.copyWith(
          status: NotificationsStatus.ready, items: read(ownerKey)));
      await _sub?.cancel();
      _sub = _box.watch(key: _key(ownerKey)).listen((_) {
        if (!isClosed) emit(state.copyWith(items: read(_ownerKey)));
      });
    } catch (_) {
      _say(LocaleCubit.strings.couldNotLoadTheNotifications, status: NotificationsStatus.failure);
    }
  }

  Future<void> retry() => load(_ownerKey);

  // ── Tabs ────────────────────────────────────────────────────────────────
  /// null = الكل
  void selectTab(NotificationGroup? group) => emit(group == null
      ? state.copyWith(clearTab: true)
      : state.copyWith(tab: group));

  // ── Actions ─────────────────────────────────────────────────────────────
  Future<void> markRead(String id) async {
    if (!state.items.any((n) => n.id == id && !n.isRead)) return;
    await _update([
      for (final n in state.items) n.id == id ? n.copyWith(isRead: true) : n,
    ]);
  }

  Future<void> markAllRead() async {
    if (state.unreadCount() == 0) return;
    await _update([for (final n in state.items) n.copyWith(isRead: true)]);
    _say(LocaleCubit.strings.allNotificationsMarkedAsRead);
  }

  /// The card button (assistant: release the slot, patient: confirm booking).
  /// The card becomes its "done" version (doneTitle / doneBody / doneBadge).
  Future<void> performAction(String id) async {
    final matches = state.items
        .where((n) => n.id == id && n.actionLabel != null && !n.isDone);
    if (matches.isEmpty) return;
    final item = matches.first;
    await _update([
      for (final n in state.items)
        n.id == id
            ? n.copyWith(
                isRead: true,
                urgent: false,
                isDone: true,
                doneAt: DateTime.now())
            : n,
    ]);
    // الإلغاء: بلّغ المرضى اللي في القائمة الذكية إن فيه معاد فضي
    // (تطبيق المريض بيحفظهم في box المواعيد تحت المفتاح smart_waitlist)
    if (item.kind == NotificationKind.cancellation) {
      final doctorName = item.data['doctorName']?.toString() ?? '';
      final date = item.data['date']?.toString() ?? '';
      if (doctorName.isNotEmpty && date.isNotEmpty) {
        // إشعار فيه بيانات المعاد: قدّمه لأول واحد في قائمة الانتظار لنفس
        // الدكتور واليوم (بترتيب الانضمام) مع قفل المعاد له 10 دقائق
        await offerSlotToNextWaiter(
          doctorName: doctorName,
          date: date,
          time: item.data['time']?.toString() ?? '',
          skipPatient: item.data['patientName']?.toString(),
        );
      } else {
        // كروت قديمة من غير بيانات المعاد: الإشعار العام زي ما هو
        final wl =
            HiveService.box(HiveService.appointments).get('smart_waitlist');
        if (wl is List && wl.isNotEmpty) {
          await addTo(
            'patient:me',
            NotificationModel(
              id: 'slot-${item.id}-${DateTime.now().millisecondsSinceEpoch}',
              kind: NotificationKind.slotAvailable,
              title: 'موعد متاح الآن',
              body: 'تم إخلاء موعد، يمكنك حجزه من قائمة الانتظار الذكية.',
              createdAt: DateTime.now(),
            ),
          );
        }
      }
    }
    _say(item.doneMessage ?? LocaleCubit.strings.actionDone);
  }

  /// زرار «رفض» على عرض الموعد: الكارت يتحول لنسخة «تم الرفض»، والقفل
  /// يتحرر فورًا والعرض يروح للي بعده في القائمة على طول.
  Future<void> declineOffer(String id) async {
    final matches = state.items.where((n) => n.id == id && !n.isDone);
    if (matches.isEmpty) return;
    final item = matches.first;
    await _update([
      for (final n in state.items)
        n.id == id
            ? n.copyWith(
                isRead: true,
                urgent: false,
                isDone: true,
                doneAt: DateTime.now(),
                doneTitle: LocaleCubit.strings.offerDeclined,
                doneBody:
                    'المعاد اتحرر واتعرض على اللي بعده في قائمة الانتظار.',
                doneMessage: LocaleCubit.strings.offerDeclinedAndPassedTo)
            : n,
    ]);
    await declineSlotOffer(
      id,
      doctorName: item.data['doctorName']?.toString() ?? '',
      date: item.data['date']?.toString() ?? '',
      time: item.data['time']?.toString() ?? '',
      patientName: item.data['patientName']?.toString() ?? '',
    );
    _say(LocaleCubit.strings.offerDeclinedAndPassedTo);
  }

  // ── helpers ─────────────────────────────────────────────────────────────
  Future<void> _update(List<NotificationModel> items) async {
    emit(state.copyWith(items: items));
    await _write(_ownerKey, items);
  }

  void _say(String text, {NotificationsStatus? status}) {
    emit(state.copyWith(
        status: status, message: text, messageId: state.messageId + 1));
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
