import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Web app "Tabibak Admin" of the existing tabibak-bfa76 project.
/// Used ONLY by the admin entry point (admin_main.dart). The mobile app keeps
/// using firebase_options.dart, which is not touched. These web values are
/// identifiers, not secrets: Firestore Rules protect the data.
class AdminFirebaseOptions {
  AdminFirebaseOptions._();

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBlGyFGxsu1eY3-dNttkHTPYT43OzkY88o',
    authDomain: 'tabibak-bfa76.firebaseapp.com',
    projectId: 'tabibak-bfa76',
    storageBucket: 'tabibak-bfa76.firebasestorage.app',
    messagingSenderId: '422501525931',
    appId: '1:422501525931:web:00f6a89a12c44d9d36caee',
  );
}
