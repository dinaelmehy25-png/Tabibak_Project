# Tabibak (طبيبك) – Architecture

Flutter · Cubit (flutter_bloc) · GetX navigation · Hive · Dio (API, to be connected) · Firebase (Auth + FCM)

## Dependency rule
`views → cubit → Hive boxes (core/storage/hive_service.dart)`
When the backend is connected: `cubit → DioClient (core/network)` for the API, and Firebase Auth (login) and FCM (push notifications).
`core/` never imports from `features/` (except `core/constants/user_role.dart`, which points to each role's home screen).
Features never import each other; shared models live in `core/models/`.

## Navigation (GetX)
No router/route table. Navigate with the screen widget itself:

| الحالة | الكود |
|---|---|
| فتح شاشة (مع رجوع) | `Get.to(() => const DoctorsDirectoryScreen())` |
| استبدال الشاشة الحالية | `Get.off(() => const BookingResultScreen())` |
| مسح كل الشاشات اللي قبلها | `Get.offAll(() => const PatientHomeScreen())` |
| رجوع | `Get.back()` |

Parameters go through the constructor: `Get.to(() => DoctorProfileScreen(doctorId: id))`.

## Local database (Hive)
`HiveService.init()` runs in `main()`. Models are stored as Maps (`toMap()` / `fromMap()`), no code generation:
```dart
final box = HiveService.box(HiveService.users);
await box.put(user.id, user.toMap());
final user = UserModel.fromMap(box.get(id));
```

## Role selection (first launch only)
`SplashScreen` reads `HiveService.role`:
- `null` (first launch / after logout) → `AccountTypeScreen`
- saved role → `Get.offAll(() => role.homeScreen)`

After a successful login: `HiveService.saveRole(role)`. On logout: `HiveService.logout()` then `Get.offAll(() => const AccountTypeScreen())`.

## Validation
`core/utils/validator_extension.dart` — extension on `String?`:
`validator: (v) => v.validateEgyptianPhone`

## Tree
```
lib/
├── core
│   ├── constants
│   │   ├── api_endpoints.dart
│   │   ├── app_assets.dart
│   │   ├── app_colors.dart
│   │   └── user_role.dart
│   ├── error
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   ├── models
│   │   ├── appointment_model.dart
│   │   └── queue_ticket_model.dart
│   ├── network
│   │   ├── api_result.dart
│   │   ├── auth_interceptor.dart
│   │   └── dio_client.dart
│   ├── services
│   │   ├── file_picker_service.dart
│   │   ├── permissions_service.dart
│   │   └── push_notification_service.dart
│   ├── storage
│   │   └── hive_service.dart
│   ├── theme
│   │   ├── app_theme.dart
│   │   └── text_styles.dart
│   ├── utils
│   │   ├── date_formatter.dart
│   │   └── validator_extension.dart
│   └── widgets
│       ├── app_background.dart
│       ├── app_bottom_sheet.dart
│       ├── app_toast.dart
│       ├── app_top_bar.dart
│       ├── avatar.dart
│       ├── custom_button.dart
│       ├── custom_loading.dart
│       ├── custom_text_field.dart
│       ├── doctor_card.dart
│       ├── empty_state.dart
│       ├── error_state.dart
│       ├── otp_field.dart
│       ├── queue_ticket_tile.dart
│       ├── role_bottom_nav.dart
│       ├── section_card.dart
│       ├── skeleton_list.dart
│       └── status_badge.dart
├── features
│   ├── assistant
│   │   ├── cubit
│   │   │   ├── assistant_queue_cubit.dart
│   │   │   └── assistant_queue_state.dart
│   │   ├── models
│   │   │   ├── cash_booking_model.dart
│   │   │   └── queue_control_model.dart
│   │   └── views
│   │       ├── assistant_home_screen.dart
│   │       ├── booking_approval_requests_screen.dart
│   │       ├── cash_collection_summary_screen.dart
│   │       ├── live_queue_control_screen.dart
│   │       └── manual_cash_booking_screen.dart
│   ├── auth
│   │   ├── cubit
│   │   │   ├── auth_cubit.dart
│   │   │   └── auth_state.dart
│   │   ├── models
│   │   │   ├── login_request.dart
│   │   │   ├── register_request.dart
│   │   │   └── user_model.dart
│   │   └── views
│   │       ├── account_type_screen.dart
│   │       ├── forgot_password_screen.dart
│   │       ├── medical_staff_login_screen.dart
│   │       ├── patient_login_screen.dart
│   │       ├── register_screen.dart
│   │       ├── splash_screen.dart
│   │       └── verify_doctor_code_screen.dart
│   ├── doctor
│   │   ├── cubit
│   │   │   ├── doctor_view_records_logic
│   │   │   │   └── cubit
│   │   │   │       ├── doctor_view_records_cubit.dart
│   │   │   │       └── doctor_view_records_state.dart
│   │   │   ├── edit_doctor_profile_logic
│   │   │   │   └── cubit
│   │   │   │       ├── edit_doctor_profile_cubit.dart
│   │   │   │       └── edit_doctor_profile_state.dart
│   │   │   ├── manage_schedule_logic
│   │   │   │   └── cubit
│   │   │   │       ├── manage_schedule_cubit.dart
│   │   │   │       └── manage_schedule_state.dart
│   │   │   ├── consultation_cubit.dart
│   │   │   ├── consultation_state.dart
│   │   │   ├── doctor_dashboard_cubit.dart
│   │   │   ├── doctor_dashboard_state.dart
│   │   │   ├── prescription_cubit.dart
│   │   │   └── prescription_state.dart
│   │   ├── models
│   │   │   ├── drug_model.dart
│   │   │   ├── prescription_model.dart
│   │   │   └── schedule_model.dart
│   │   └── views
│   │       ├── consultation_screen.dart
│   │       ├── doctor_dashboard_screen.dart
│   │       ├── doctor_view_records_screen.dart
│   │       ├── e_prescription_screen.dart
│   │       ├── edit_doctor_profile_screen.dart
│   │       ├── manage_assistants_screen.dart
│   │       ├── manage_schedule_screen.dart
│   │       └── pharmacy_catalog_screen.dart
│   ├── notifications
│   │   ├── cubit
│   │   │   ├── notifications_cubit.dart
│   │   │   └── notifications_state.dart
│   │   ├── models
│   │   │   └── notification_model.dart
│   │   └── views
│   │       ├── assistant_notifications_screen.dart
│   │       ├── doctor_notifications_screen.dart
│   │       └── patient_notifications_screen.dart
│   └── patient
│       ├── cubit
│       │   ├── booking_cubit.dart
│       │   ├── booking_state.dart
│       │   ├── live_queue_cubit.dart
│       │   ├── live_queue_state.dart
│       │   ├── patient_home_cubit.dart
│       │   └── patient_home_state.dart
│       ├── models
│       │   ├── doctor_model.dart
│       │   └── medical_record_model.dart
│       └── views
│           ├── book_appointment_screen.dart
│           ├── booking_result_screen.dart
│           ├── doctor_profile_screen.dart
│           ├── doctors_directory_screen.dart
│           ├── live_queue_tracker_screen.dart
│           ├── my_appointments_waitlist_screen.dart
│           ├── patient_home_screen.dart
│           ├── patient_medical_records_screen.dart
│           ├── patient_profile_screen.dart
│           └── paymob_webview_screen.dart
├── l10n
│   ├── app_ar.arb
│   ├── app_en.arb
│   ├── app_localizations.dart
│   ├── app_localizations_ar.dart
│   └── app_localizations_en.dart
├── app.dart
├── main.dart
└── main_preview.dart
```

## API & Firebase (not connected yet)
- `core/network/dio_client.dart` + `core/constants/api_endpoints.dart` are ready: set `--dart-define=API_BASE_URL=...`. The token is kept in Hive (`HiveService.saveToken`).
- Firebase: `firebase_core`, `firebase_auth` (login / register / password reset), `firebase_messaging`, `flutter_local_notifications` are enabled in `pubspec.yaml`. Run `flutterfire configure`, then uncomment `Firebase.initializeApp(...)` in `main.dart` and implement `core/services/push_notification_service.dart`.

## Next steps
1. `flutter pub get`, add the font files to `assets/fonts/`, run `flutter gen-l10n`.
2. Implement screens one feature at a time: models (`toMap`/`fromMap`) → cubit → view. Screens are placeholders until then.
