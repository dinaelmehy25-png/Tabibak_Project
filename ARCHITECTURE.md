# Tabibak (طبيبك) – Architecture

Flutter · Cubit (flutter_bloc) · GetX navigation · Hive (local cache) · Firebase Auth + Cloud Firestore + FCM · Cloudinary (images)

Firestore is the shared source of truth. Hive is the local cache the screens read from, so the app opens and keeps working without a network. There is no REST backend and no Dio client: `core/network/` was removed.

## Dependency rule
`views → cubit → Hive boxes (core/storage/hive_service.dart) → ClinicSyncService → Firestore`

- A view never touches Hive or Firestore directly; it calls a cubit method and rebuilds on the emitted state.
- A cubit decides, the model converts maps, `HiveService` only reads and writes boxes, `ClinicSyncService` is the only class that talks to Firestore.
- `core/` never imports from `features/` (except `core/constants/user_role.dart`, which points to each role's home screen).
- Features never import each other. Shared models live in `core/models/`.

## Navigation (GetX)
No router/route table. Navigate with the screen widget itself:

| الحالة | الكود |
|---|---|
| فتح شاشة (مع رجوع) | `Get.to(() => const DoctorsDirectoryScreen())` |
| استبدال الشاشة الحالية | `Get.off(() => const BookingResultScreen())` |
| مسح كل الشاشات اللي قبلها | `Get.offAll(() => const PatientHomeScreen())` |
| رجوع | `Get.back()` |

Parameters go through the constructor: `Get.to(() => DoctorProfileScreen(doctorId: id))`.
Each feature keeps its own navigation helper (`patient_navigation.dart`, `doctor_navigation.dart`) so a screen never builds a route by hand.

## State (Cubit + Equatable)
One cubit and one immutable state class per screen or flow, under `features/<feature>/cubit/<flow>_logic/`. The screen provides the cubit, calls a method, and only the widgets reading that state rebuild. States extend `Equatable`, so an identical emission does not repaint.

- Auth is four small cubits (login, register, password, session) sharing one `AuthSessionHelper`.
- Notifications is one cubit for every role; the `ownerKey` on each item decides whose list it is.
- Queue control holds the whole day in one state object: current, next, waiting, done, absent.
- A section that lives inside a page (the home waitlist, for example) uses that page's cubit and model, not a cubit of its own.

## Local storage (Hive)
`HiveService.init()` runs in `main()`. Models are stored as plain Maps (`toMap()` / `fromMap()`), so there is no code generation and no `build_runner` step.

```dart
final box = HiveService.box(HiveService.users);
await box.put(user.id, user.toMap());
final user = UserModel.fromMap(box.get(id));
```

Boxes: `session`, `users`, `doctors`, `appointments`, `prescriptions`, `notifications`, `medical_records`, `queue`, `consultations`, `doctor_dashboard`, `clinic_assistants`, `medicine_guide`, `patient_profile`, `favorite_doctors`.

The `session` box holds the role, the saved language, the display name, the clinic name, "remember me", the linked doctor for an assistant (id + name), and the last account uid used on the device. `logout()` clears the session keys, the queue and the doctor's own boxes, so a second account on the same phone never sees the first one's data.

## Cloud (Firebase)
`Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` runs after Hive opens. The admin dashboard is a separate entry point (`admin_main.dart` + `admin_firebase_options.dart`) and is deployed to Firebase Hosting.

Everything shared lives under one clinic document, `clinics/main`:

| Path | What it holds |
|---|---|
| `clinics/main/queue_days/{date}_{doctorKey}` | One day's queue for one doctor. `{date}_clinic` is the shared queue; documents without a suffix are the legacy single-clinic queue and still work. |
| `clinics/main/appointments/{id}` | A patient's upcoming appointments |
| `clinics/main/smart_waitlist/{id}` | The smart waitlist (offers, 10-minute hold per offer) |
| `clinics/main/booking_requests/{id}` | Cash booking requests waiting for the assistant |
| `clinics/main/slot_holds/{id}` | Temporary slot hold while a patient is booking (10 minutes, 15 for a cash request) |
| `clinics/main/doctors/{id}` | Published doctors: profile and schedule |
| `clinics/main/notifications/{id}` | Notifications for every role, filtered by `ownerKey` |
| `clinics/main/prescriptions/{id}` | Prescriptions sent to a patient, filtered by `patientKey` |
| `clinics/main/consultations/{id}` | One consultation session: diagnosis and notes |
| `clinics/main/patient_records/{patientKey}` | The patient's shared medical record |

Top-level collections: `users`, `assistants`, `assistant_invites`, `admins`, `emails`.

### ClinicSyncService
`core/services/clinic_sync_service.dart` is the only Firestore client in the app. `ClinicSyncService.start()` runs in `main()` before `runApp`.

- It opens listeners on the collections the signed-in account needs and mirrors them into Hive under the same keys the screens already read, so no screen had to change when the data moved to the cloud.
- In the other direction, a cubit writes to Hive as usual and then calls the matching push method: queue, appointments, smart waitlist, booking requests, slot holds, published doctors, notifications, prescriptions, consultations, patient records.
- `restart()` re-arms every listener after sign-in, sign-out or an account change, because the queries are keyed by uid.
- The queue listener is bound to today's date; a midnight timer and an app-resume watcher re-arm it when the day changes.
- Graceful failure: if Firebase is not configured or the network is down, every method returns quietly and the app keeps running on Hive alone.
- Queue numbers are assigned inside a transaction on the latest queue document, so two devices approving at the same moment cannot both win.

## Roles and entry
`UserRole` (patient, doctor, assistant) is the only role enum; the admin dashboard is separate.

`SplashScreen` reads `HiveService.role`:
- `null` (first launch, or after logout) → `AccountTypeScreen`
- a saved role → `Get.offAll(() => role.homeScreen)`

A doctor registers and waits for admin approval. The doctor then publishes a profile and a schedule, and invites an assistant by email; `assistant_invites` is written by the doctor, and the assistant's registration consumes the invite and links the account. After a successful login: `HiveService.saveRole(role)`. On logout: `HiveService.logout()` then `Get.offAll(() => const AccountTypeScreen())`.

## Localization
Arabic and English, generated from `l10n/app_ar.arb` and `l10n/app_en.arb` (858 keys each, `flutter gen-l10n`). `LocaleCubit` (`core/localization/locale_cubit.dart`) holds the current locale in memory, saves it to the `session` box, and flips the whole app between RTL and LTR. Screens read strings through `AppLocalizations.of(context)`; `LocaleCubit.dv` is for the few values that are stored in the database in both languages.

## Validation
`core/utils/validator_extension.dart` — extension on `String?`:
`validator: (v) => v.validateEgyptianPhone`

## Conventions
- Models: `toMap()` / `fromMap()`, no generated adapters.
- Demo data lives in a separate per-screen demo file under `models/*_demo/`, never inside the real models.
- One screen per file, one cubit + one state per flow.
- No package is added without asking the team leader.

## Known gaps
- No automated end-to-end test. The flows are verified by hand on a device.
- FCM is wired, but delivery is only proven on a single device.
- iOS is not built or tested; Android only.
- Firestore security rules are still permissive; they need to be tightened before this is used by a real clinic.
- The card payment screen is a demo flow (`confirmDemoPayment`), not a real gateway.

## Tree
```
lib/
├── core/
│   ├── constants/
│   │   ├── app_assets.dart
│   │   ├── app_colors.dart
│   │   └── user_role.dart
│   ├── localization/
│   │   └── locale_cubit.dart
│   ├── models/
│   │   └── queue_ticket_model.dart
│   ├── services/
│   │   ├── clinic_sync_service.dart
│   │   ├── cloudinary_upload.dart
│   │   ├── file_picker_service.dart
│   │   ├── permissions_service.dart
│   │   ├── profile_photo_helper.dart
│   │   └── push_notification_service.dart
│   ├── storage/
│   │   └── hive_service.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── text_styles.dart
│   ├── utils/
│   │   ├── date_formatter.dart
│   │   └── validator_extension.dart
│   └── widgets/
│       ├── account_type_card.dart
│       ├── app_background.dart
│       ├── app_bottom_sheet.dart
│       ├── app_toast.dart
│       ├── app_top_bar.dart
│       ├── auth_custom_text_field.dart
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
│       ├── social_buttons_row.dart
│       └── status_badge.dart
├── features/
│   ├── admin/
│   │   ├── cubits/
│   │   │   ├── admin_cubit.dart
│   │   │   └── admin_state.dart
│   │   ├── models/
│   │   │   └── doctor_request.dart
│   │   └── views/
│   │       ├── admin_gate.dart
│   │       ├── admin_login_screen.dart
│   │       ├── doctor_details_dialog.dart
│   │       ├── doctor_requests_screen.dart
│   │       ├── language_switch.dart
│   │       └── status_badge.dart
│   ├── assistant/
│   │   ├── cubit/
│   │   │   ├── assistant_home_logic/
│   │   │   │   ├── assistant_home_cubit.dart
│   │   │   │   └── assistant_home_state.dart
│   │   │   ├── assistant_profile_logic/
│   │   │   │   ├── assistant_profile_cubit.dart
│   │   │   │   └── assistant_profile_state.dart
│   │   │   ├── assistant_queue_logic/
│   │   │   │   ├── assistant_queue_cubit.dart
│   │   │   │   └── assistant_queue_state.dart
│   │   │   ├── assistants_logic/
│   │   │   │   ├── assistants_cubit.dart
│   │   │   │   └── assistants_state.dart
│   │   │   ├── booking_approval_logic/
│   │   │   │   ├── booking_approval_cubit.dart
│   │   │   │   └── booking_approval_state.dart
│   │   │   └── manual_cash_booking_logic/
│   │   │       ├── manual_cash_booking_cubit.dart
│   │   │       └── manual_cash_booking_state.dart
│   │   ├── models/
│   │   │   ├── .gitkeep
│   │   │   ├── assistant_home_model.dart
│   │   │   ├── assistant_profile_model.dart
│   │   │   ├── booking_approval_model.dart
│   │   │   ├── cash_booking_model.dart
│   │   │   └── queue_control_model.dart
│   │   └── views/
│   │       ├── .gitkeep
│   │       ├── assistant_home_screen.dart
│   │       ├── assistant_profile_screen.dart
│   │       ├── booking_approval_requests_screen.dart
│   │       ├── live_queue_control_screen.dart
│   │       └── manual_cash_booking_screen.dart
│   ├── auth/
│   │   ├── cubits/
│   │   │   ├── login_logic/
│   │   │   │   ├── login_cubit.dart
│   │   │   │   └── login_state.dart
│   │   │   ├── password_logic/
│   │   │   │   ├── password_cubit.dart
│   │   │   │   └── password_state.dart
│   │   │   ├── register_logic/
│   │   │   │   ├── register_cubit.dart
│   │   │   │   └── register_state.dart
│   │   │   ├── session_logic/
│   │   │   │   ├── session_cubit.dart
│   │   │   │   └── session_state.dart
│   │   │   ├── auth_messages.dart
│   │   │   └── auth_session_helper.dart
│   │   ├── models/
│   │   │   ├── .gitkeep
│   │   │   ├── login_request.dart
│   │   │   ├── register_request.dart
│   │   │   └── user_model.dart
│   │   └── views/
│   │       ├── .gitkeep
│   │       ├── account_type_screen.dart
│   │       ├── check_email_screen.dart
│   │       ├── forgot_password_screen.dart
│   │       ├── login_screen.dart
│   │       ├── register_screen.dart
│   │       ├── splash_screen.dart
│   │       └── terms_and_conditions_screen.dart
│   ├── doctor/
│   │   ├── cubit/
│   │   │   ├── consultation_logic/
│   │   │   │   ├── consultation_cubit.dart
│   │   │   │   └── consultation_state.dart
│   │   │   ├── doctor_dashboard_logic/
│   │   │   │   ├── doctor_dashboard_cubit.dart
│   │   │   │   └── doctor_dashboard_state.dart
│   │   │   ├── doctor_view_records_logic/
│   │   │   │   ├── doctor_view_records_cubit.dart
│   │   │   │   └── doctor_view_records_state.dart
│   │   │   ├── e_prescription_logic/
│   │   │   │   ├── prescription_cubit.dart
│   │   │   │   └── prescription_state.dart
│   │   │   ├── edit_doctor_profile_logic/
│   │   │   │   ├── edit_doctor_profile_cubit.dart
│   │   │   │   └── edit_doctor_profile_state.dart
│   │   │   ├── manage_schedule_logic/
│   │   │   │   ├── manage_schedule_cubit.dart
│   │   │   │   └── manage_schedule_state.dart
│   │   │   ├── pharmacy_logic/
│   │   │   │   ├── medicine_guide_cubit.dart
│   │   │   │   └── medicine_guide_state.dart
│   │   │   └── .gitkeep
│   │   ├── models/
│   │   │   ├── consultation/
│   │   │   │   └── consultation_model.dart
│   │   │   ├── doctor_dashboard/
│   │   │   │   └── doctor_dashboard_model.dart
│   │   │   ├── doctor_view_records/
│   │   │   │   ├── medical_document_model.dart
│   │   │   │   └── patient_brief_model.dart
│   │   │   ├── e_prescription/
│   │   │   │   └── prescription_model.dart
│   │   │   ├── edit_doctor_profile/
│   │   │   │   └── doctor_profile_model.dart
│   │   │   ├── manage_schedule/
│   │   │   │   └── schedule_model.dart
│   │   │   ├── pharmacy/
│   │   │   │   ├── drug_model.dart
│   │   │   │   └── drug_repository.dart
│   │   │   ├── .gitkeep
│   │   │   └── doctor_publish_model.dart
│   │   └── views/
│   │       ├── .gitkeep
│   │       ├── consultation_screen.dart
│   │       ├── doctor_dashboard_screen.dart
│   │       ├── doctor_navigation.dart
│   │       ├── doctor_view_records_screen.dart
│   │       ├── e_prescription_screen.dart
│   │       ├── edit_doctor_profile_screen.dart
│   │       ├── manage_schedule_screen.dart
│   │       └── pharmacy_catalog_screen.dart
│   ├── notifications/
│   │   ├── cubit/
│   │   │   ├── notifications_cubit.dart
│   │   │   └── notifications_state.dart
│   │   ├── models/
│   │   │   ├── .gitkeep
│   │   │   └── notification_model.dart
│   │   └── views/
│   │       ├── .gitkeep
│   │       ├── assistant_notifications_screen.dart
│   │       ├── doctor_notifications_screen.dart
│   │       ├── notification_kind_ui.dart
│   │       └── patient_notifications_screen.dart
│   └── patient/
│       ├── cubit/
│       │   ├── appointments_cubit_state/
│       │   │   ├── appointments_cubit.dart
│       │   │   └── appointments_state.dart
│       │   ├── bookin_cuibt_state/
│       │   │   ├── booking_cubit.dart
│       │   │   └── booking_state.dart
│       │   ├── doctor_directory_logic/
│       │   │   ├── doctor_directory_cubit.dart
│       │   │   └── doctor_directory_state.dart
│       │   ├── doctor_profile_logic/
│       │   │   ├── doctor_profile_cubit.dart
│       │   │   └── doctor_profile_state.dart
│       │   ├── live_queue_cuibt_state/
│       │   │   ├── live_queue_cubit.dart
│       │   │   └── live_queue_state.dart
│       │   ├── medical_record_logic/
│       │   │   ├── medical_record_cubit.dart
│       │   │   └── medical_record_state.dart
│       │   ├── patient_home_logic/
│       │   │   ├── patient_home_cubit.dart
│       │   │   └── patient_home_state.dart
│       │   ├── patient_profile_logic/
│       │   │   ├── patient_profile_cubit.dart
│       │   │   └── patient_profile_state.dart
│       │   └── payment_cuibt_state/
│       │       ├── payment_cubit.dart
│       │       └── payment_state.dart
│       ├── models/
│       │   ├── appointmemt_model_demo/
│       │   │   └── appointment_model.dart
│       │   ├── booking_ result_model_demo/
│       │   │   ├── booking_appointment_model.dart
│       │   │   ├── booking_doctor.dart
│       │   │   └── booking_result_model.dart
│       │   ├── liveQueue_model_demo/
│       │   │   └── live_queue_model.dart
│       │   ├── myoppintment_model_demo/
│       │   │   └── my_appointments_model.dart
│       │   ├── paymemt_sccess_model_demo/
│       │   │   ├── payment_model.dart
│       │   │   └── payment_success_model.dart
│       │   ├── paymob_model_demo/
│       │   │   └── paymob_webview_model.dart
│       │   ├── .gitkeep
│       │   ├── doctor_directory_model.dart
│       │   ├── doctor_model.dart
│       │   ├── medical_record_model.dart
│       │   ├── patient_model.dart
│       │   ├── published_doctors_model.dart
│       │   ├── slot_hold_model.dart
│       │   └── specialty_model.dart
│       └── views/
│           ├── .gitkeep
│           ├── book_appointment_screen.dart
│           ├── booking_result_screen.dart
│           ├── doctor_profile_screen.dart
│           ├── doctors_directory_screen.dart
│           ├── document_preview.dart
│           ├── live_queue_tracking_screen.dart
│           ├── my_appointments_waitlist_screen.dart
│           ├── patient_home_screen.dart
│           ├── patient_medical_records_screen.dart
│           ├── patient_navigation.dart
│           ├── patient_profile_screen.dart
│           ├── payment_screen.dart
│           ├── payment_success_screen.dart
│           └── paymob_webview_screen.dart
├── l10n/
│   ├── app_ar.arb
│   ├── app_en.arb
│   ├── app_localizations.dart
│   ├── app_localizations_ar.dart
│   └── app_localizations_en.dart
├── admin_firebase_options.dart
├── admin_main.dart
├── app.dart
├── firebase_options.dart
├── main.dart
└── main_preview.dart
```
