import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'landingpage.dart';
import 'home.dart'; // Pastikan file home.dart sudah dibuat

void main() async {
  // Pastikan binding Flutter sudah siap sebelum inisialisasi async
  WidgetsFlutterBinding.ensureInitialized();

  // Integrasi Supabase dengan kredensial project kamu
  await Supabase.initialize(
    url: 'https://gmqjwbcomlciwhwersgo.supabase.co',
    anonKey: 'sb_publishable_duzmcjq9P43UUqSVldWBDA_sJ_soEuv',
  );

  runApp(const MyApp());
}

// Global helper untuk mempermudah akses client Supabase di seluruh aplikasi
final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Logika untuk mengecek apakah ada session user yang aktif
    final session = supabase.auth.currentSession;

    return MaterialApp(
      title: 'Credit Monitor App',
      debugShowCheckedModeBanner: false,
      
      // Tema global yang modern & konsisten
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF1A233A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5D8BF4),
          primary: const Color(0xFF1A233A),
        ),
        fontFamily: 'SF Pro Display',
        scaffoldBackgroundColor: Colors.white,
      ),
      
      // Jika ada session (sudah login), langsung ke HomePage. Jika tidak, ke LandingPageV2.
      home: session != null ? const HomePage() : const LandingPageV2(),
    );
  }
}