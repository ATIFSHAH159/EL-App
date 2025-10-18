import 'package:elderlyze_app/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:elderlyze_app/Theme/App_colors.dart';
import 'package:elderlyze_app/Services/fcm_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');

    // Initialize FCM Service (with error handling)
    try {
      final fcmService = FCMService();
      await fcmService.init();
      print('✅ FCM Service initialized successfully');
    } catch (fcmError) {
      print('⚠️ FCM Service initialization failed (non-critical): $fcmError');
      // Continue app initialization even if FCM fails
    }
  } catch (e) {
    print('❌ Firebase initialization error: $e');
    // Continue app initialization even if Firebase fails
  }

  runApp(const ElderlyzeApp());
}

class ElderlyzeApp extends StatelessWidget {
  const ElderlyzeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elderlyze',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bg,
        primaryColor: AppColors.primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          background: AppColors.bg,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: AppColors.text),
          titleLarge: TextStyle(
            color: AppColors.primary600,
            fontWeight: FontWeight.bold,
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.secondary,
        ),
      ),
      home: const SplashScreen(), // Start at Splash Screen
    );
  }
}
