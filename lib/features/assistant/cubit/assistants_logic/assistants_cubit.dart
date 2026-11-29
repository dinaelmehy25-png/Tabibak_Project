import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/storage/hive_service.dart';

part 'assistants_state.dart';

/// دعوة المساعدين من الهوم: إرسال/إلغاء دعوة، وعرض وفك ربط المساعدين.
/// الدعوة مستند assistant_invites/{email بحروف صغيرة}، والمساعد بعد
/// التسجيل بيتكتب له assistants/{uid} فيه doctorId.
class AssistantsCubit extends Cubit<AssistantsState> {
  AssistantsCubit() : super(const AssistantsState()) {
    _listen();
  }

  final _db = FirebaseFirestore.instance;
  StreamSubscription? _invSub;
  StreamSubscription? _astSub;

  /// uid الطبيب في Firebase Auth. لو مفيش جلسة، نرجع للقيمة القديمة.
  String get _doctorId => FirebaseAuth.instance.currentUser?.uid ?? 'doctor:me';

  void _listen() {
    _invSub = _db
        .collection('assistant_invites')
        .where('doctorId', isEqualTo: _doctorId)
        .snapshots()
        .listen((snap) {
      final items = snap.docs
          .map((d) => AssistantInviteItem(
              email: (d.data()['email'] ?? d.id).toString()))
          .toList();
      emit(state.copyWith(invites: items));
    }, onError: (e) => debugPrint('invites listen error: $e'));

    _astSub = _db
        .collection('assistants')
        .where('doctorId', isEqualTo: _doctorId)
        .snapshots()
        .listen((snap) {
      final items = snap.docs
          .map((d) => LinkedAssistantItem(
                uid: d.id,
                name: (d.data()['username'] ?? '').toString(),
                email: (d.data()['email'] ?? '').toString(),
              ))
          .toList();
      emit(state.copyWith(assistants: items));
    }, onError: (e) => debugPrint('assistants listen error: $e'));
  }

  static final _emailRe = RegExp(r'^[^@\s/]+@[^@\s/]+\.[^@\s/]+$');

  Future<bool> sendInvite(String rawEmail) async {
    final email = rawEmail.trim().toLowerCase();
    if (!_emailRe.hasMatch(email)) {
      _msg('اكتب إيميل صحيح', error: true);
      return false;
    }
    emit(state.copyWith(sending: true));
    try {
      final doctorName = await _doctorName();
      await _db.collection('assistant_invites').doc(email).set({
        'doctorId': _doctorId,
        'doctorName': doctorName,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
      emit(state.copyWith(sending: false));
      _msg('تم إرسال الدعوة. المساعد يسجل بنفس الإيميل.');
      return true;
    } on FirebaseException catch (e) {
      emit(state.copyWith(sending: false));
      _msg(
          e.code == 'permission-denied'
              ? 'مش مسموح لك تبعت الدعوة دي (الإيميل ممكن يكون مدعو من دكتور تاني)'
              : 'تعذر إرسال الدعوة، جرّب تاني',
          error: true);
      return false;
    }
  }

  /// اسم الدكتور: من Hive، ولو مش محفوظ (جلسة قديمة) من users/{uid}.
  Future<String> _doctorName() async {
    final saved = (HiveService.userName ?? '').trim();
    if (saved.isNotEmpty) return saved;
    try {
      final snap = await _db.collection('users').doc(_doctorId).get();
      final name = (snap.data()?['name'] ?? '').toString().trim();
      if (name.isNotEmpty) await HiveService.saveProfile(name: name);
      return name;
    } catch (e) {
      debugPrint('doctor name read skipped: $e');
      return '';
    }
  }

  Future<void> cancelInvite(String email) async {
    try {
      await _db
          .collection('assistant_invites')
          .doc(email.trim().toLowerCase())
          .delete();
      _msg('تم إلغاء الدعوة');
    } on FirebaseException {
      _msg('تعذر إلغاء الدعوة', error: true);
    }
  }

  /// فك ارتباط المساعد (بيمسح assistants/{uid}؛ حسابه نفسه بيفضل موجود).
  Future<void> unlinkAssistant(String uid) async {
    try {
      await _db.collection('assistants').doc(uid).delete();
      _msg('تم فك ارتباط المساعد');
    } on FirebaseException {
      _msg('تعذر فك الارتباط', error: true);
    }
  }

  void _msg(String text, {bool error = false}) => emit(state.copyWith(
      message: text, messageId: state.messageId + 1, isError: error));

  @override
  Future<void> close() {
    _invSub?.cancel();
    _astSub?.cancel();
    return super.close();
  }
}