import 'dart:async';
import 'package:flutter/material.dart';

class SuksesSelesaiPage extends StatefulWidget {
  const SuksesSelesaiPage({super.key});

  @override
  State<SuksesSelesaiPage> createState() => _SuksesSelesaiPageState();
}

class _SuksesSelesaiPageState extends State<SuksesSelesaiPage> {
  @override
  void initState() {
    super.initState();
    // Otomatis kembali ke Dashboard Admin setelah 3 detik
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
                // Ikon Centang Hijau (Konsisten)
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 120,
                  color: Color(0xFF2ECC71),
                ),
                SizedBox(height: 16),

                // Teks "Success" Hijau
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

                // Deskripsi Sub-teks Validasi Selesai
                Text(
                  'Laporan Telah Sah & Selesai',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Status laporan berhasil diubah menjadi Selesai.',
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