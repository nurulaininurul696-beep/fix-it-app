import 'dart:async';
import 'package:flutter/material.dart';

class SuccessAlokasiPage extends StatefulWidget {
  const SuccessAlokasiPage({super.key});

  @override
  State<SuccessAlokasiPage> createState() => _SuccessAlokasiPageState();
}

class _SuccessAlokasiPageState extends State<SuccessAlokasiPage> {
  @override
  void initState() {
    super.initState();
    // Efek Splash Screen: Otomatis kembali ke Dashboard Admin setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard_admin');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 1. Ikon Centang Hijau (Konsisten dengan halaman sukses mahasiswa)
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 120,
                  color: Color(0xFF2ECC71), // Warna hijau cerah sukses
                ),
                SizedBox(height: 16),

                // 2. Teks "Success" Hijau
                Text(
                  'Success',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2ECC71),
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 20),

                // 3. Deskripsi Sub-teks Khusus Alur Alokasi Admin
                Text(
                  'Notifikasi Instruksi Kerja Berhasil Dikirim',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Petugas lapangan akan segera menerima tugas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}