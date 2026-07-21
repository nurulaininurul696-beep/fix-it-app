import 'dart:async';
import 'package:flutter/material.dart';

class SuccessScreenPage extends StatefulWidget {
  const SuccessScreenPage({super.key});

  @override
  State<SuccessScreenPage> createState() => _SuccessScreenPageState();
}

class _SuccessScreenPageState extends State<SuccessScreenPage> {
  @override
  void initState() {
    super.initState();
    // Efek Splash Screen: Otomatis kembali ke Dashboard Teknisi setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        // Membersihkan antrean halaman dan kembali ke Dashboard Teknisi sebagai root utama
        Navigator.popUntil(context, ModalRoute.withName('/dashboard_teknisi'));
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
                // 1. Ikon Centang Hijau (Konsisten dengan halaman sukses lainnya)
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

                // 3. Deskripsi Sub-teks Khusus Alur Update Teknisi
                Text(
                  'Laporan sedang dalam perbaikan',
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