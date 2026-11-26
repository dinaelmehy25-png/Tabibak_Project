 import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/storage/hive_service.dart';
import '../models/notification_demo.dart';
import '../models/notification_model.dart';

part 'notifications_state.dart';

/// ONE cubit for the notifications of every role (doctor, assistant, patient).
///
/// [ownerKey] decides whose list it is: "doctor:me", "assistant:me", "patient:me".
/// Data lives in Hive: box `HiveService.notifications`, key `list:<ownerKey>`.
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

  static List<NotificationModel> read(String ownerKey) {
    final raw = _box.get(_key(ownerKey));
    if (raw is! List) return [];
    return raw
        .map((e) =>
            NotificationModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> _write(String ownerKey, List<NotificationModel> items) =>
      _box.put(_key(ownerKey), items.map((n) => n.toMap()).toList());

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

  /// For the bell badge of the dashboards / home screens.
  static int unreadCountOf(String ownerKey) =>
      read(ownerKey).where((n) => !n.isRead).length;

  // ── Load ────────────────────────────────────────────────────────────────
  Future<void> load(String ownerKey) async {
    _ownerKey = ownerKey;
    emit(state.copyWith(status: NotificationsStatus.loading));
    try {
      if (!_box.containsKey(_key(ownerKey))) {
        await _write(ownerKey, NotificationDemo.forOwner(ownerKey));
      }
      emit(state.copyWith(
          status: NotificationsStatus.ready, items: read(ownerKey)));
      await _sub?.cancel();
      _sub = _box.watch(key: _key(ownerKey)).listen((_) {
        if (!isClosed) emit(state.copyWith(items: read(_ownerKey)));
      });
    } catch (_) {
      _say('تعذّر تحميل التنبيهات', status: NotificationsStatus.failure);
    }
  }

  Future<void> retry() => load(_ownerKey);

  // ── Tabs ────────────────────────────────────────────────────────────────
  /// null = الكل
  void selectTab(NotificationGroup? group) => emit(
      group == null ? state.copyWith(clearTab: true) : state.copyWith(tab: group));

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
    _say('تم تحديد كل التنبيهات كمقروءة');
  }

  /// The card button (assistant: release the slot, patient: confirm booking).
  /// The card becomes its "done" version (doneTitle / doneBody / doneBadge).
  Future<void> performAction(String id) async {
    final matches = state.items.where(
        (n) => n.id == id && n.actionLabel != null && !n.isDone);
    if (matches.isEmpty) return;
    final item = matches.first;
    await _update([
      for (final n in state.items)
        n.id == id
            ? n.copyWith(
                isRead: true, urgent: false, isDone: true, doneAt: DateTime.now())
            : n,
    ]);
    // الإلغاء: بلّغ المرضى اللي في القائمة الذكية إن فيه معاد فضي
    // (تطبيق المريض بيحفظهم في box المواعيد تحت المفتاح smart_waitlist)
    if (item.kind == NotificationKind.cancellation) {
      final wl = HiveService.box(HiveService.appointments).get('smart_waitlist');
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
    _say(item.doneMessage ?? 'تم تنفيذ الإجراء');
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
