import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'state/app_state.dart';
import 'screens/main_screen.dart';
import 'screens/login_screen.dart';
import 'services/notification_service.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }
  
  final prefs = await SharedPreferences.getInstance();
  await NotificationService.instance.initialize();
  final bool isLoggedIn = prefs.containsKey('user_id');

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تطبيق المتجر',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B2FC9),
          primary: const Color(0xFF8B2FC9),
          secondary: const Color(0xFFE91E8C),
          tertiary: const Color(0xFFFFB6D9),
          surface: Colors.white,
          surfaceContainerLowest: const Color(0xFFF9F4FF),
        ),
        scaffoldBackgroundColor: const Color(0xFFF9F4FF),
        useMaterial3: true,
        fontFamily: 'Cairo',
        appBarTheme: AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFF2D1A47),
          titleTextStyle: const TextStyle(
            color: Color(0xFF2D1A47),
            fontSize: 22,
            fontWeight: FontWeight.w800,
            fontFamily: 'Cairo',
          ),
          iconTheme: const IconThemeData(color: Color(0xFF8B2FC9)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B2FC9),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFF8B2FC9).withValues(alpha: 0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF8B2FC9), width: 2),
          ),
          labelStyle: const TextStyle(color: Color(0xFF8B2FC9)),
          prefixIconColor: const Color(0xFF8B2FC9),
        ),
        cardTheme: CardThemeData(
          elevation: 6,
          shadowColor: const Color(0xFF8B2FC9).withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: Color(0xFF8B2FC9),
          unselectedItemColor: Color(0xFFB0A0C0),
          backgroundColor: Colors.white,
          elevation: 20,
        ),
      ),
      home: widget.isLoggedIn ? MainScreen(state: _appState) : const LoginScreen(),
      // ─── Global font-scale clamp: prevents layout breaks when the user
      //     changes system font size. Keeps scale between 85% and 115%.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final clampedScaler = media.textScaler.clamp(
          minScaleFactor: 0.85,
          maxScaleFactor: 1.15,
        );
        return MediaQuery(
          data: media.copyWith(textScaler: clampedScaler),
          child: child!,
        );
      },
    );
  }
}
