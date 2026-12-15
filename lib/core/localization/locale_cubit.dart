 import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../storage/hive_service.dart';

/// لغة التطبيق كله (عربي / English). الحالة هي الـ Locale نفسه، وبتتحفظ في
/// Hive (HiveService.saveAppLanguage) فبترجع بعد قفل التطبيق. app.dart بيقرأها
/// ويبدّل اللغة والاتجاه (RTL/LTR) تلقائيًا، وكل مفاتيح التبديل في التطبيق
/// بتنادي setLanguage هنا بس.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(_cur);

  /// اللغة الحالية في الذاكرة. بتتقرأ من Hive مرة واحدة عند أول استخدام،
  /// وبعد كده [setLanguage] هي اللي بتحدّثها فورًا — عشان [dv] و[strings]
  /// والشاشة يبقوا كلهم على نفس اللغة في نفس اللحظة.
  static Locale _cur = Locale(HiveService.appLanguage);

  static Locale get current => _cur;

  /// نصوص اللغة الحالية من غير BuildContext (رسائل الكيوبتات).
  static AppLocalizations get strings => lookupAppLocalizations(current);

  static const Map<String, String> _dataAr2En = {
    'استشاري - دكتوراه جامعة القاهرة': 'Consultant - PhD, Cairo University',
    'استشاري - زمالة الكلية الملكية': 'Consultant - Royal College Fellowship',
    'أمراض القلب والأوعية الدموية': 'Cardiovascular Diseases',
    'ممارس عام - بكالوريوس الطب': 'General Practitioner - MBBCh',
    'أمراض الباطنية والسكر': 'Internal Medicine and Diabetes',
    'جراحة العظام والمفاصل': 'Orthopedic and Joint Surgery',
    'مسكنات ومضادات التهاب': 'Painkillers and anti-inflammatories',
    'أدوية الضغط والسكر': 'Blood pressure and diabetes medicines',
    'طب وجراحة الأسنان': 'Dentistry and Dental Surgery',
    'طب وجراحة العيون': 'Ophthalmology and Eye Surgery',
    'أخصائي - ماجستير': "Specialist - Master's",
    'النساء والتوليد': 'Obstetrics and Gynecology',
    'إعادة / استشارة': 'Follow-up / consultation',
    'الوادي الجديد': 'New Valley',
    'المخ والأعصاب': 'Neurology',
    'البحر الأحمر': 'Red Sea',
    'قيد الانتظار': 'Pending',
    'قيد المراجعة': 'Under review',
    'مضادات حيوية': 'Antibiotics',
    'الإسماعيلية': 'Ismailia',
    'نساء وتوليد': 'Obstetrics and Gynecology',
    'الإسكندرية': 'Alexandria',
    'شمال سيناء': 'North Sinai',
    'جنوب سيناء': 'South Sinai',
    'طب الأطفال': 'Pediatrics',
    'القليوبية': 'Qalyubia',
    'كفر الشيخ': 'Kafr El Sheikh',
    'مدينة نصر': 'Nasr City',
    'مخ وأعصاب': 'Neurology',
    'الدقهلية': 'Dakahlia',
    'المنوفية': 'Menoufia',
    'بني سويف': 'Beni Suef',
    'المنصورة': 'Mansoura',
    'الثلاثاء': 'Tuesday',
    'الأربعاء': 'Wednesday',
    'كشف جديد': 'New visit',
    'القاهرة': 'Cairo',
    'الشرقية': 'Sharqia',
    'الغربية': 'Gharbia',
    'البحيرة': 'Beheira',
    'بورسعيد': 'Port Said',
    'المعادي': 'Maadi',
    'الإثنين': 'Monday',
    'الاثنين': 'Monday',
    'الجيزة': 'Giza',
    'السويس': 'Suez',
    'الفيوم': 'Fayoum',
    'المنيا': 'Minya',
    'الأقصر': 'Luxor',
    'الخميس': 'Thursday',
    'الجمعة': 'Friday',
    'فبراير': 'February',
    'سبتمبر': 'September',
    'أكتوبر': 'October',
    'نوفمبر': 'November',
    'ديسمبر': 'December',
    'تحاليل': 'Tests',
    'متابعة': 'Follow-up',
    'دمياط': 'Damietta',
    'أسيوط': 'Assiut',
    'سوهاج': 'Sohag',
    'أسوان': 'Aswan',
    'مطروح': 'Matrouh',
    'الدقي': 'Dokki',
    'باطنة': 'Internal Medicine',
    'أطفال': 'Pediatrics',
    'أسنان': 'Dentistry',
    'مكتمل': 'Completed',
    'مقبول': 'Approved',
    'مرفوض': 'Rejected',
    'موقوف': 'Suspended',
    'السبت': 'Saturday',
    'الأحد': 'Sunday',
    'اليوم': 'Today',
    'يناير': 'January',
    'أبريل': 'April',
    'يونيو': 'June',
    'يوليو': 'July',
    'أغسطس': 'August',
    'طنطا': 'Tanta',
    'عظام': 'Orthopedics',
    'أنثى': 'Female',
    'مؤكد': 'Confirmed',
    'ملغي': 'Cancelled',
    'ملغى': 'Cancelled',
    'متاح': 'available',
    'غداً': 'Tomorrow',
    'بكرة': 'Tomorrow',
    'مارس': 'March',
    'مايو': 'May',
    'الكل': 'All',
    'قنا': 'Qena',
    'رمد': 'Ophthalmology',
    'قلب': 'Cardiology',
    'ذكر': 'Male',
    '، ': ', ',
  };

  /// تعريب قيم البيانات المخزنة (محافظة، تخصص، حالة...) وقت العرض بس. القيمة
  /// المخزنة بتفضل عربي زي ما هي. في العربي، أو لو القيمة مش معروفة، بترجع
  /// زي ما هي. في English بتبدّل كل عبارة معروفة جوه النص.
  static String dv(String? v) {
    if (v == null || v.isEmpty) return v ?? '';
    if (_cur.languageCode == 'ar') return v;
    var out = v;
    for (final e in _dataAr2En.entries) {
      if (out.contains(e.key)) out = out.replaceAll(e.key, e.value);
    }
    out = out
        .replaceAllMapped(RegExp(r'(\d)\s*م(?![\u0600-\u06FF])'), (m) => '${m[1]} PM')
        .replaceAllMapped(RegExp(r'(\d)\s*ص(?![\u0600-\u06FF])'), (m) => '${m[1]} AM');
    return out;
  }

  /// لقب الدكتور وقت العرض: «د.» في العربي، و«Dr.» في الإنجليزي. اللقب
  /// متخزن جوه الاسم نفسه في الداتا (بيتضاف في edit_doctor_profile_cubit)،
  /// فبنستبدله هنا وقت العرض بس، والقيمة المخزنة بتفضل زي ما هي.
  static String doctorLabel(String? name) {
    final v = (name ?? '').trim();
    if (v.isEmpty) return '';
    if (_cur.languageCode == 'ar') return v;
    return v.replaceFirst(RegExp(r'^د\.?\s*'), 'Dr. ');
  }

  bool get isArabic => state.languageCode == 'ar';

  /// [code]: «ar» أو «en». أي قيمة تانية بتتجاهل.
  Future<void> setLanguage(String code) async {
    if (code != 'ar' && code != 'en') return;
    if (code == _cur.languageCode) return;
    // اللغة في الذاكرة الأول عشان الشاشة و[dv] يتغيّروا في نفس اللحظة،
    // والحفظ في Hive بعده — مش بيأثر على سرعة التبديل.
    _cur = Locale(code);
    emit(_cur);
    await HiveService.saveAppLanguage(code);
  }
}
