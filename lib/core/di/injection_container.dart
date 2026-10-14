import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/dio_client.dart';
import '../network/socket_client.dart';
import '../services/file_picker_service.dart';
import '../services/permissions_service.dart';
import '../services/speech_service.dart';
import '../session/session_cubit.dart';
import '../storage/prefs.dart';
import '../storage/secure_storage.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');

  final sp = await SharedPreferences.getInstance();

  // Storage
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage());
  sl.registerLazySingleton<AppPrefs>(() => AppPrefs(sp));

  // Session
  sl.registerLazySingleton<SessionCubit>(
      () => SessionCubit(tokens: sl(), prefs: sl()));

  // Network
  sl.registerLazySingleton<DioClient>(() => DioClient(
        tokens: sl(),
        onUnauthorized: () => sl<SessionCubit>().signOut(),
      ));
  sl.registerFactory<SocketClient>(() => SocketClient());

  // Services
  sl.registerLazySingleton<PermissionsService>(() => PermissionsService());
  sl.registerLazySingleton<FilePickerService>(() => FilePickerService());
  sl.registerLazySingleton<SpeechService>(() => SpeechService());

  // Features register their repositories / cubits in their own module files:
  // registerAuthModule(sl); registerPatientModule(sl); ...
}
