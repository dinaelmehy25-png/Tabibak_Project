# Tabibak (طبيبك) – Architecture

Flutter · MVVM (Cubit) · GetIt · go_router · Dio

## Dependency rule
`views → viewmodels (Cubit) → repositories → datasources → DioClient / SocketClient`
`core/` never imports from `features/`. Features never import each other; shared models live in `core/models/`.

## Tree
```
tabibak_app/
├── assets
│   ├── fonts
│   ├── icons
│   └── images
│       └── tabibak_logo.png
├── lib
│   ├── core
│   │   ├── constants
│   │   │   ├── api_endpoints.dart
│   │   │   ├── app_assets.dart
│   │   │   └── app_colors.dart
│   │   ├── di
│   │   │   └── injection_container.dart
│   │   ├── error
│   │   │   ├── exceptions.dart
│   │   │   └── failures.dart
│   │   ├── models
│   │   │   ├── appointment_model.dart
│   │   │   └── queue_ticket_model.dart
│   │   ├── network
│   │   │   ├── api_result.dart
│   │   │   ├── auth_interceptor.dart
│   │   │   ├── dio_client.dart
│   │   │   └── socket_client.dart
│   │   ├── router
│   │   │   ├── app_router.dart
│   │   │   └── routes.dart
│   │   ├── services
│   │   │   ├── file_picker_service.dart
│   │   │   ├── permissions_service.dart
│   │   │   ├── push_notification_service.dart
│   │   │   └── speech_service.dart
│   │   ├── session
│   │   │   ├── session_cubit.dart
│   │   │   └── user_role.dart
│   │   ├── storage
│   │   │   ├── prefs.dart
│   │   │   └── secure_storage.dart
│   │   ├── theme
│   │   │   ├── app_theme.dart
│   │   │   └── text_styles.dart
│   │   ├── utils
│   │   │   ├── date_formatter.dart
│   │   │   └── validators.dart
│   │   └── widgets
│   │       ├── app_background.dart
│   │       ├── app_bottom_sheet.dart
│   │       ├── app_toast.dart
│   │       ├── app_top_bar.dart
│   │       ├── avatar.dart
│   │       ├── custom_button.dart
│   │       ├── custom_loading.dart
│   │       ├── custom_text_field.dart
│   │       ├── doctor_card.dart
│   │       ├── empty_state.dart
│   │       ├── error_state.dart
│   │       ├── otp_field.dart
│   │       ├── queue_ticket_tile.dart
│   │       ├── role_bottom_nav.dart
│   │       ├── section_card.dart
│   │       ├── skeleton_list.dart
│   │       └── status_badge.dart
│   ├── features
│   │   ├── assistant
│   │   │   ├── data
│   │   │   │   ├── datasources
│   │   │   │   │   └── assistant_remote_datasource.dart
│   │   │   │   └── repositories
│   │   │   │       ├── assistant_repository.dart
│   │   │   │       └── assistant_repository_impl.dart
│   │   │   ├── models
│   │   │   │   ├── cash_booking_model.dart
│   │   │   │   └── queue_control_model.dart
│   │   │   ├── viewmodels
│   │   │   │   ├── assistant_queue_cubit.dart
│   │   │   │   └── assistant_queue_state.dart
│   │   │   └── views
│   │   │       ├── assistant_home_screen.dart
│   │   │       ├── booking_approval_requests_screen.dart
│   │   │       ├── cash_collection_summary_screen.dart
│   │   │       ├── live_queue_control_screen.dart
│   │   │       └── manual_cash_booking_screen.dart
│   │   ├── auth
│   │   │   ├── data
│   │   │   │   ├── datasources
│   │   │   │   │   └── auth_remote_datasource.dart
│   │   │   │   └── repositories
│   │   │   │       ├── auth_repository.dart
│   │   │   │       └── auth_repository_impl.dart
│   │   │   ├── models
│   │   │   │   ├── login_request.dart
│   │   │   │   ├── register_request.dart
│   │   │   │   └── user_model.dart
│   │   │   ├── viewmodels
│   │   │   │   ├── auth_cubit.dart
│   │   │   │   └── auth_state.dart
│   │   │   └── views
│   │   │       ├── account_type_screen.dart
│   │   │       ├── forgot_password_screen.dart
│   │   │       ├── medical_staff_login_screen.dart
│   │   │       ├── patient_login_screen.dart
│   │   │       ├── register_screen.dart
│   │   │       ├── splash_screen.dart
│   │   │       └── verify_doctor_code_screen.dart
│   │   ├── doctor
│   │   │   ├── data
│   │   │   │   ├── datasources
│   │   │   │   │   └── doctor_remote_datasource.dart
│   │   │   │   └── repositories
│   │   │   │       ├── doctor_repository.dart
│   │   │   │       └── doctor_repository_impl.dart
│   │   │   ├── models
│   │   │   │   ├── drug_model.dart
│   │   │   │   ├── prescription_model.dart
│   │   │   │   └── schedule_model.dart
│   │   │   ├── viewmodels
│   │   │   │   ├── consultation_cubit.dart
│   │   │   │   ├── consultation_state.dart
│   │   │   │   ├── doctor_dashboard_cubit.dart
│   │   │   │   ├── doctor_dashboard_state.dart
│   │   │   │   ├── prescription_cubit.dart
│   │   │   │   └── prescription_state.dart
│   │   │   └── views
│   │   │       ├── consultation_screen.dart
│   │   │       ├── doctor_dashboard_screen.dart
│   │   │       ├── doctor_view_records_screen.dart
│   │   │       ├── e_prescription_screen.dart
│   │   │       ├── edit_doctor_profile_screen.dart
│   │   │       ├── manage_assistants_screen.dart
│   │   │       ├── manage_schedule_screen.dart
│   │   │       ├── pharmacy_catalog_screen.dart
│   │   │       └── voice_recording_screen.dart
│   │   ├── notifications
│   │   │   ├── data
│   │   │   │   ├── datasources
│   │   │   │   │   └── notifications_remote_datasource.dart
│   │   │   │   └── repositories
│   │   │   │       ├── notifications_repository.dart
│   │   │   │       └── notifications_repository_impl.dart
│   │   │   ├── models
│   │   │   │   └── notification_model.dart
│   │   │   ├── viewmodels
│   │   │   │   ├── notifications_cubit.dart
│   │   │   │   └── notifications_state.dart
│   │   │   └── views
│   │   │       ├── assistant_notifications_screen.dart
│   │   │       ├── doctor_notifications_screen.dart
│   │   │       └── patient_notifications_screen.dart
│   │   └── patient
│   │       ├── data
│   │       │   ├── datasources
│   │       │   │   └── patient_remote_datasource.dart
│   │       │   └── repositories
│   │       │       ├── patient_repository.dart
│   │       │       └── patient_repository_impl.dart
│   │       ├── models
│   │       │   ├── doctor_model.dart
│   │       │   └── medical_record_model.dart
│   │       ├── viewmodels
│   │       │   ├── booking_cubit.dart
│   │       │   ├── booking_state.dart
│   │       │   ├── live_queue_cubit.dart
│   │       │   ├── live_queue_state.dart
│   │       │   ├── patient_home_cubit.dart
│   │       │   └── patient_home_state.dart
│   │       └── views
│   │           ├── book_appointment_screen.dart
│   │           ├── booking_result_screen.dart
│   │           ├── doctor_profile_screen.dart
│   │           ├── doctors_directory_screen.dart
│   │           ├── live_queue_tracker_screen.dart
│   │           ├── my_appointments_waitlist_screen.dart
│   │           ├── patient_home_screen.dart
│   │           ├── patient_medical_records_screen.dart
│   │           ├── patient_profile_screen.dart
│   │           └── paymob_webview_screen.dart
│   ├── l10n
│   │   ├── app_ar.arb
│   │   └── app_en.arb
│   ├── app.dart
│   └── main.dart
├── test
│   ├── core
│   │   └── validators_test.dart
│   └── features
│       ├── assistant
│       ├── auth
│       ├── doctor
│       ├── notifications
│       └── patient
├── .env.example
├── ARCHITECTURE.md
├── analysis_options.yaml
├── l10n.yaml
└── pubspec.yaml
```

## Next steps
1. `flutter pub get`, add the font files to `assets/fonts/`, run `flutter gen-l10n`.
2. Implement features one module at a time: models → datasource → repository → cubit → view.
3. Register each module's dependencies in a `register<Feature>Module(sl)` function called from `initDependencies()`.
