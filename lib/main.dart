import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/services/clinic_sync_service.dart';
import 'core/services/push_notification_service.dart';
import 'core/storage/hive_service.dart';
import 'features/notifications/cubit/notifications_cubit.dart';
import 'features/notifications/models/notification_model.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  await HiveService.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // مزامنة الداتا المشتركة (الطابور/المواعيد/الدعوات...) مع Firestore
  await ClinicSyncService.start();

  try {
    final push = FcmPushNotificationService();
    await push.init();

    // أي إشعار يوصل يتحفظ في قايمة الإشعارات
    push.onMessage.listen((m) => NotificationsCubit.addTo(
          'doctor:me',
          NotificationModel.fromPayload(
            id: m['id'] as String,
            title: m['title'] as String?,
            body: m['body'] as String?,
            data: Map<String, dynamic>.from(m['data'] as Map),
            receivedAt: m['receivedAt'] as DateTime?,
          ),
        ));

    debugPrint('FCM TOKEN: ${await push.deviceToken()}');
  } catch (e) {
    debugPrint('PUSH ERROR: $e');
  }

  runApp(const TabibakApp());
}
