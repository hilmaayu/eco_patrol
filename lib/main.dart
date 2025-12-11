import 'dart:io'; // 1. TAMBAHKAN IMPORT INI
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Import Screen & Provider
import 'package:eco_patrol/providers/auth_provider.dart';
import 'package:eco_patrol/screens/auth/login_screen.dart';
import 'package:eco_patrol/screens/dashboard/dashboard_screen.dart';

// 2. TAMBAHKAN CLASS INI DI PALING BAWAH FILE (ATAU DI ATAS MAIN)
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load file .env sebelum aplikasi jalan
  await dotenv.load(fileName: ".env");

  // Inisialisasi Firebase
  await Firebase.initializeApp();

  // Inisialisasi SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // 3. AKTIFKAN BYPASS SERTIFIKAT DISINI
  HttpOverrides.global = MyHttpOverrides();

  // ProviderScope
  runApp(ProviderScope(child: MyApp(initialPrefs: prefs)));
}

class MyApp extends ConsumerWidget {
  final SharedPreferences initialPrefs;
  const MyApp({super.key, required this.initialPrefs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Panggil fungsi cek sesi saat aplikasi mulai
    ref.read(authProvider.notifier).checkLoginStatus();

    final authState = ref.watch(authProvider);

    if (!authState.isSessionChecked) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      title: 'Eco Patrol',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: authState.currentUser != null
          ? const DashboardScreen()
          : const LoginScreen(),
    );
  }
}
