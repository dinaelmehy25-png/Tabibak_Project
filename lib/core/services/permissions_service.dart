import 'package:permission_handler/permission_handler.dart';

class PermissionsService {
  Future<bool> microphone() async => (await Permission.microphone.request()).isGranted;
  Future<bool> camera() async => (await Permission.camera.request()).isGranted;
  Future<bool> photos() async => (await Permission.photos.request()).isGranted;
  Future<bool> notifications() async =>
      (await Permission.notification.request()).isGranted;

  Future<void> openSettings() => openAppSettings();
}
