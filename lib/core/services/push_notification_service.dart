/// Push notifications (FCM). Enable the firebase_* dependencies in pubspec.yaml,
/// run `flutterfire configure`, then implement the TODOs.
abstract class PushNotificationService {
  Future<void> init();
  Future<String?> deviceToken();
  Stream<Map<String, dynamic>> get onMessage;
}

class NoopPushNotificationService implements PushNotificationService {
  @override
  Future<void> init() async {}
  @override
  Future<String?> deviceToken() async => null;
  @override
  Stream<Map<String, dynamic>> get onMessage => const Stream.empty();
}
