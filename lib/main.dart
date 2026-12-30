import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart' hide FirebaseService;
import 'firebase_options.dart';

import 'constants.dart';
import 'firebase_service.dart';
import 'screens/welcome_screen.dart';

// ---------- Start of the app ----------
// Firebase must start BEFORE runApp
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Seed sample rooms & reviews once if Firestore is empty
  try {
    await FirebaseService.seedSampleData();
  } catch (e) {
    // Ignore seed error on startup (e.g. if offline)
  }
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lumora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kMocha,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: kBg,
      ),

      home: const WelcomeScreen(),
    );
  }
}
