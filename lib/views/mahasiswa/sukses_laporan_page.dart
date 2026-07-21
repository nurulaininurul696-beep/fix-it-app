import 'dart:async';
import 'package:flutter/material.dart';

class SuksesLaporanPage extends StatefulWidget {
  const SuksesLaporanPage({super.key});

  @override
  State<SuksesLaporanPage> createState() => _SuksesLaporanPageState();
}

class _SuksesLaporanPageState extends State<SuksesLaporanPage> {
  @override
  void initState() { // PERBAIKAN: Karakter aneh sudah dihapus bersih di sini
    super.initState();
    // Efek Splash Screen: Otomatis kembali ke Dashboard setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard_mhs');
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
                // 1. Ikon Centang Hijau sesuai Mockup Figma Anda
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
                    fontWeight: FontWeight.w900, // PERBAIKAN: Menggunakan w900 (pengganti .black)
                    color: Color(0xFF2ECC71),
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 20),

                // 3. Deskripsi Sub-teks Laporan
                Text(
                  'Laporan Kerusakan Berhasil Diajukan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Teknisi Sarpras akan segera memeriksa ruangan.',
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