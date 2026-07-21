import 'dart:async';
import 'package:flutter/material.dart';

class SuccessPerbaikanSelesaiPage extends StatefulWidget {
  const SuccessPerbaikanSelesaiPage({super.key});

  @override
  State<SuccessPerbaikanSelesaiPage> createState() => _SuccessPerbaikanSelesaiPageState();
}

class _SuccessPerbaikanSelesaiPageState extends State<SuccessPerbaikanSelesaiPage> {
  @override
  void initState() {
    super.initState();
    // Berpindah otomatis kembali langsung ke Dashboard Utama setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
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
                // 1. Ikon Centang Hijau
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 120,
                  color: Color(0xFF2ECC71),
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

                // 3. Deskripsi Sub-teks Khusus Laporan Diperbarui
                Text(
                  'Data berhasil diperbarui ke server umum.',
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