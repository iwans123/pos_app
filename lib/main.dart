import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Wajib diimport untuk akses SystemChrome
import 'splash_screen.dart';

void main() async {
  // 1. Pastikan inisialisasi Flutter sudah siap sebelum menjalankan perintah lain
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Kunci orientasi ke mode Landscape (Mendatar)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const MinimalPosApp());
}

class MinimalPosApp extends StatelessWidget {
  const MinimalPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Minimal POS',
      theme: ThemeData(
        // Tips: Tambahkan font atau skema warna utama agar konsisten
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        primarySwatch: Colors.blue, // Membantu komponen bawaan seperti tombol
        primaryColor: Colors.black,
      ),
      home: const SplashScreen(),
    );
  }
}
