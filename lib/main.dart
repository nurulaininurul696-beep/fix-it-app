import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:fix_it/views/auth/splash_page.dart';
import 'package:fix_it/views/auth/login_page.dart';

import 'package:fix_it/views/mahasiswa/sukses_laporan_page.dart';
import 'package:fix_it/views/mahasiswa/buat_laporan_page.dart';
import 'package:fix_it/views/mahasiswa/dashboard_mhs_page.dart';
import 'package:fix_it/views/mahasiswa/profile_mhs_page.dart';

import 'package:fix_it/views/admin/dashboard_admin_page.dart';
import 'package:fix_it/views/admin/profile_admin_page.dart';
import 'package:fix_it/views/admin/manajemen_akun_page.dart';
import 'package:fix_it/views/admin/validasi_kerja_page.dart';
import 'package:fix_it/views/admin/alokasi_teknisi_page.dart';
import 'package:fix_it/views/admin/success_alokasi_page.dart';
import 'package:fix_it/views/admin/sukses_selesai_page.dart';
import 'package:fix_it/views/admin/rekap_laporan_page.dart';

import 'package:fix_it/views/teknisi/dashboard_teknisi_page.dart';
import 'package:fix_it/views/teknisi/review_keluhan_page.dart';
import 'package:fix_it/views/teknisi/layar_kerja_update_page.dart';
import 'package:fix_it/views/teknisi/success_screen_page.dart';
import 'package:fix_it/views/teknisi/update_laporan_selesai_page.dart';
import 'package:fix_it/views/teknisi/success_perbaikan_selesai_page.dart';
import 'package:fix_it/views/teknisi/profile_teknisi_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Inisialisasi Firebase dengan opsi manual yang sama baik untuk Web maupun Mobile (Android/iOS)
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCFHzgsvY3EKmb3KydQ2Sxi0kfMpSW_zMc",
        authDomain: "fix-it-a9a3c.firebaseapp.com",
        databaseURL: "https://fix-it-a9a3c-default-rtdb.asia-southeast1.firebasedatabase.app",
        projectId: "fix-it-a9a3c",
        storageBucket: "fix-it-a9a3c.firebasestorage.app",
        messagingSenderId: "447917513326",
        appId: "1:447917513326:web:50f7aa51922cb06a32247f",
      ),
    );
  } catch (e) {
    debugPrint("❌ Firebase gagal memuat: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fix It',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashPage(),
        '/login': (context) => const LoginPage(),

        // Mahasiswa
        '/dashboard_mhs': (context) => const DashboardMhsPage(),
        '/buat_laporan': (context) => const BuatLaporanPage(),
        '/profile_mhs': (context) => const ProfileMhsPage(),
        '/sukses_laporan': (context) => const SuksesLaporanPage(),

        // Admin
        '/dashboard_admin': (context) => const DashboardAdminPage(),
        '/profile_admin': (context) => const ProfileAdminPage(),
        '/manajemen_akun': (context) => const ManajemenAkunPage(),
        '/validasi_kerja': (context) => const ValidasiKerjaPage(),
        '/alokasi_teknisi': (context) => const AlokasiTeknisiPage(),
        '/success_alokasi': (context) => const SuccessAlokasiPage(),
        '/sukses_selesai': (context) => const SuksesSelesaiPage(),
        '/rekap_laporan': (context) => const RekapLaporanPage(),

        // Teknisi
        '/dashboard_teknisi': (context) => const DashboardTeknisiPage(),
        '/review_keluhan': (context) => const ReviewKeluhanPage(),
        '/layar_kerja_update': (context) => const LayarKerjaUpdatePage(),
        '/success_screen': (context) => const SuccessScreenPage(),
        '/update_laporan_selesai': (context) => const UpdateLaporanSelesaiPage(),
        '/success_perbaikan_selesai': (context) => const SuccessPerbaikanSelesaiPage(),
        '/profile_teknisi': (context) => const ProfileTeknisiPage(),
      },
    );
  }
}