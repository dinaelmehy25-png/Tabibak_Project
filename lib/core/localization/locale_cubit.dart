import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../storage/hive_service.dart';

/// لغة التطبيق كله (عربي / English). الحالة هي الـ Locale نفسه، وبتتحفظ في
/// Hive (HiveService.saveAppLanguage) فبترجع بعد قفل التطبيق. app.dart بيقرأها
/// ويبدّل اللغة والاتجاه (RTL/LTR) تلقائيًا، وكل مفاتيح التبديل في التطبيق
/// بتنادي setLanguage هنا بس.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(current);

  /// اللغة المحفوظة على الجهاز (الافتراضي عربي). static عشان الكيوبتات اللي
  /// مفيش معاها BuildContext تجيب نصها من [strings].
  static Locale get current => Locale(HiveService.appLanguage);

  /// نصوص اللغة الحالية من غير BuildContext (رسائل الكيوبتات).
  static AppLocalizations get strings => lookupAppLocalizations(current);

  bool get isArabic => state.languageCode == 'ar';

  /// [code]: «ar» أو «en». أي قيمة تانية بتتجاهل.
  Future<void> setLanguage(String code) async {
    if (code != 'ar' && code != 'en') return;
    if (code == state.languageCode) return;
    await HiveService.saveAppLanguage(code);
    emit(Locale(code));
  }
}
