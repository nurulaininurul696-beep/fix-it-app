import 'dart:async';
import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Berpindah secara otomatis ke halaman login tunggal setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menggunakan warna latar belakang mint/toska muda sesuai mockup figma
      backgroundColor: const Color(0xFFD3F4EE),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Utama "Fix.It" menggunakan kombinasi RichText agar warnanya presisi
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 54,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1.0,
                ),
                children: [
                  TextSpan(
                    text: 'Fix',
                    style: TextStyle(color: Color(0xFF003366)), // Biru Navy Gelap
                  ),
                  TextSpan(
                    text: '.',
                    style: TextStyle(color: Color(0xFF5BA4BF)), // Biru Muda/Aksen
                  ),
                  TextSpan(
                    text: 'It',
                    style: TextStyle(color: Color(0xFF4682B4)), // Steel Blue
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Sub-teks keterangan aplikasi di bawah logo
            const Text(
              'E-Reporting Sarpras Universitas',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF003366), // Diselaraskan dengan warna teks utama
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}