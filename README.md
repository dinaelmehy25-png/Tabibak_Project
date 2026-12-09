# طبيبك | Tabibak 🩺

تطبيق رعاية صحية وحجز كشوفات للسوق المصري، مبني بـ **Flutter**، بيدعم العربي (RTL) والإنجليزي، وفيه ثلاثة أنواع مستخدمين: **مريض** و**طبيب** و**مساعد عيادة** — والتلاتة شغالين على نفس قاعدة البيانات في الوقت الحقيقي، ومعاهم **لوحة إدارة** على الويب.

A Flutter healthcare & appointment-booking app for the Egyptian market (Arabic RTL + English) with three roles: **Patient**, **Doctor**, **Clinic Assistant** — all working on the same real-time database, plus a **web admin dashboard**.

## ✨ المميزات | Features

**المريض**
- تسجيل ودخول (إيميل، أو Google / Facebook) واستعادة كلمة المرور.
- البحث عن دكتور، دليل الدكاترة، وبروفايل الدكتور بمواعيده وسعر الكشف.
- حجز موعد من جدول الدكتور الفعلي، بطريقتين دفع: **كاش في العيادة** أو **دفع أونلاين** (تجريبي)، والميعاد بيتقفل مؤقتًا لحد ما الحجز يتأكد.
- «مواعيدي» بحالة كل حجز، مع الإلغاء والتعديل.
- متابعة الدور لحظيًا ورقم الدور في الطابور.
- قائمة انتظار ذكية لما مفيش مواعيد متاحة.
- السجل الطبي (المريض بيكمله بنفسه)، واستقبال الروشتة من الدكتور.
- إشعارات بعدّاد غير مقروء، بروفايل بصورة، وتبديل اللغة عربي / إنجليزي.

**الطبيب**
- لوحة تحكم بحالات اليوم، والتحصيل (كاش وأونلاين)، وطابور المرضى.
- الطابور وجلسة الكشف، وحفظ نتيجة الكشف.
- روشتة إلكترونية بتوصل للمريض في التطبيق.
- دليل الأدوية.
- عرض السجلات الطبية للمرضى.
- إدارة الجدول: أيام العمل والمواعيد والأجازات وعدد الحالات اليومي.
- تعديل البروفايل، ودعوة مساعد بالبريد الإلكتروني.
- إشعارات.

**مساعد العيادة**
- التسجيل بدعوة من الدكتور على الإيميل (من غير كود دخول).
- إدارة الطابور: شريط 7 أيام، دخول / غياب، «تم التحصيل» للمرضى الكاش، رجوع المريض للانتظار، وعدّاد «حضور اليوم X من Y».
- الموافقة على طلبات الحجز أو رفضها بسبب بيوصل للمريض.
- حجز يدوي ودفع كاش من العيادة.
- قائمة الانتظار الذكية و«إتاحة الموعد» لأول واحد في القائمة.
- بروفايل وإشعارات.

**الإدارة (Admin — ويب)**
- مراجعة طلبات تسجيل الدكاترة (قيد المراجعة / مقبول / مرفوض) مع صورة الكارنيه.
- قبول أو رفض بذكر السبب، وإيقاف أو إعادة تفعيل دكتور.

## 🧰 التقنيات | Tech Stack
| الجزء | الأداة |
|---|---|
| Framework | Flutter (Dart 3.4+) |
| State management | Cubit (flutter_bloc + equatable) |
| Navigation | GetX (`Get.to` / `Get.off` / `Get.offAll` / `Get.back`) |
| Local database | Hive (كاش محلي على الجهاز) |
| Shared database | Cloud Firestore (`cloud_firestore`) |
| Authentication | Firebase Auth (إيميل + Google + Facebook) |
| Notifications | Firebase Cloud Messaging + flutter_local_notifications |
| Image upload | Cloudinary (unsigned upload) لصور البروفايل وكروت الدكاترة |
| Localization | Flutter gen-l10n + `LocaleCubit` (عربي / إنجليزي واتجاه RTL/LTR) |
| Fonts | Readex Pro (الخط الأساسي)، Cairo، Lato |

## 🏗️ البنية | Architecture
- التدفق: `views → cubit → Hive`، و`ClinicSyncService` هو اللي بيربط الـHive بـFirestore (بيسمع التغييرات ويكتبها، فالبيانات بتتحدّث على كل الأجهزة).
- Feature-first: `lib/core` للثوابت والخدمات والتخزين، و`lib/features` لكل دور: `patient` / `doctor` / `assistant` / `admin` / `auth` / `notifications`.
- Firestore فيه شجرة العيادة المشتركة `clinics/main` (الدكاترة، طابور كل يوم، طلبات الحجز، قفل المواعيد، الروشتات، نتائج الكشف، سجلات المرضى) وكمان `users` و`assistants` و`assistant_invites` و`admins`.
- Hive بيفضل كاش محلي، وFirestore هو المصدر الحقيقي للبيانات.
- نقطة الدخول `lib/main.dart`، ولوحة الإدارة ليها نقطة دخول منفصلة `lib/admin_main.dart`.
- تفاصيل أكتر في [`ARCHITECTURE.md`](ARCHITECTURE.md).

## 🚀 التشغيل | Getting Started
المتطلبات: Flutter SDK (Dart 3.4+)، جهاز أو إيميوليتور أندرويد، ومشروع Firebase مربوط بالتطبيق.

```bash
git clone https://github.com/dinaelmehy25-png/Tabibak_Project.git
cd Tabibak_Project
flutter pub get
flutter gen-l10n
flutter run
```

- إعدادات Firebase: حط ملفات مشروعك (`android/app/google-services.json` و`firebase_options.dart`) قبل التشغيل. التطبيق مسجل على Firebase بمعرّف `com.tabibak.app`.
- لوحة الإدارة: `flutter run -d chrome -t lib/admin_main.dart`.

## 👥 للتيم | Team
| العضو | GitHub | الجزء |
|---|---|---|
| عبدالله | [Abd7allah](https://github.com/Abd7allah) | كل فيتشرز مساعد العيادة |
| دينا | [dinaelmehy25-png](https://github.com/dinaelmehy25-png) | عرض سجلات المريض للدكتور، تعديل بروفايل الدكتور، إدارة الجدول، إشعارات الدكتور |
| ريتاج | [retagelsayed900-a11y](https://github.com/retagelsayed900-a11y) | جلسة الكشف، لوحة تحكم الدكتور، الروشتة، دليل الأدوية |
| شهد | [ShahdRabea-2005](https://github.com/ShahdRabea-2005) | الحجز والدفع (قسم المريض) |
| شهاب | [Shehabeldien](https://github.com/Shehabeldien) | بروفايل الدكتور، الصفحة الرئيسية للمريض، بروفايل المريض، السجلات الطبية |
| سندس | [Sondos-maher](https://github.com/Sondos-maher) | الأوثنتيكيشن (تسجيل الدخول والحسابات) |

قواعد الشغل:
- ما تشتغلوش على `main` مباشرة: branch لكل feature وافتحوا Pull Request.
- قبل ما تبدأوا: `git pull`.
- كل دور ليه فولدره تحت `lib/features/`، والشاشات في `views/` والـcubit في `cubit/` والموديلات في `models/`.
