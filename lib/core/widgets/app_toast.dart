import 'package:flutter/material.dart';

class AppToast {
  AppToast._();

  static void show(BuildContext context, String message) {
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 2),
    ));
  }
}
