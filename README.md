# طبيبك | Tabibak 🩺

تطبيق رعاية صحية وحجز كشوفات للسوق المصري، مبني بـ **Flutter**، بيدعم العربي (RTL) والإنجليزي، وفيه ثلاثة أنواع مستخدمين: **مريض** و**طبيب** و**مساعد عيادة**.

A Flutter healthcare & appointment-booking app for the Egyptian market (Arabic RTL + English) with three roles: **Patient**, **Doctor**, **Clinic Assistant**.

## 🔗 معاينة التصميم | Design Preview
نموذج تفاعلي للتطبيق (34 شاشة): [افتح المعاينة](https://claude.ai/artifact/5GXTxz8E6Tnj5Wf1uQP6w2)

## ✨ المميزات | Features
- **المريض:** تسجيل ودخول واستعادة كلمة المرور، البحث عن دكتور، حجز موعد ودفع، قائمة انتظار ذكية، متابعة الدور لحظيًا، السجل الطبي.
- **الطبيب:** لوحة تحكم، طلبات الحجز، الطابور وجلسة الكشف، روشتة إلكترونية، دليل الأدوية، إدارة الجدول والمساعدين.
- **مساعد العيادة:** الربط بالعيادة بكود دعوة، إدارة الطابور، حجز يدوي ودفع كاش.

## 🧰 التقنيات | Tech Stack
| الجزء | الأداة |
|---|---|
| Framework | Flutter |
| State management | Cubit (flutter_bloc) |
| Navigation | GetX (`Get.to` / `Get.off` / `Get.offAll` / `Get.back`) |
| Local database | Hive |
| API client | Dio (جاهز، هيتوصل لاحقًا) |
| Firebase | firebase_core / firebase_auth (تسجيل الدخول) / firebase_messaging (إشعارات) |

## 🏗️ البنية | Architecture
`views → cubit → Hive` — Feature-first (`lib/core` + `lib/features`). التفاصيل في [`ARCHITECTURE.md`](ARCHITECTURE.md).

## 🚀 التشغيل | Getting Started
```bash
git clone <repo-url>
cd tabibak_app
flutter pub get
flutter gen-l10n
flutter run
```

## 👥 للتيم | Team workflow
- ما تشتغلوش على `main` مباشرة: اعملوا branch لكل feature وافتحوا Pull Request.
- قبل ما تبدأوا: `git pull`.
- الشاشات حاليًا Placeholders، ومكان كل واحدة في `lib/features/<feature>/views/`.
