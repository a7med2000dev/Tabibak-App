import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

// Local development uses the Firebase Emulator Suite with a demo project.
// 10.0.2.2 is the computer's address as seen from the Android emulator.
// For a real phone run: flutter run --dart-define=EMULATOR_HOST=<computer IP>
const useEmulators = bool.fromEnvironment('USE_EMULATORS', defaultValue: true);
const emulatorHost = String.fromEnvironment('EMULATOR_HOST', defaultValue: '10.0.2.2');

const _demoOptions = FirebaseOptions(
  apiKey: 'demo-api-key',
  appId: '1:123456789000:android:abcdef1234567890',
  messagingSenderId: '123456789000',
  projectId: 'demo-tabibak',
  storageBucket: 'demo-tabibak.appspot.com',
);

const functionsRegion = 'europe-west1';

Future<void> setupFirebase() async {
  if (useEmulators) {
    await Firebase.initializeApp(options: _demoOptions);
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
    FirebaseFunctions.instanceFor(region: functionsRegion).useFunctionsEmulator(emulatorHost, 5001);
    await FirebaseStorage.instance.useStorageEmulator(emulatorHost, 9199);
  } else {
    await Firebase.initializeApp();
  }

  // Offline cache: the app shows the last loaded data when the internet is weak.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
}
