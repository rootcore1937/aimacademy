import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';
import 'splash_screen.dart';
import 'core/theme/app_colors.dart';
import 'services/connectivity_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Enable Firestore offline persistence so previously-read documents are
  // served from the on-device cache when offline or during slow connections.
  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
  } catch (e) {
    debugPrint('[Main] ⚠️ Failed to enable Firestore persistence: $e');
  }

  runApp(const AimAcademyApp());
}

class AimAcademyApp extends StatelessWidget {
  const AimAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AIM Academy',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFC7D2FE),
        colorSchemeSeed: AppColors.primaryBlue,
        textTheme: GoogleFonts.poppinsTextTheme(
          ThemeData.light().textTheme,
        ),
      ),
      home: const ConnectivityBanner(
        child: SplashScreen(),
      ),
    );
  }
}
