import 'dart:async';
import 'package:flutter/material.dart';

class SuksesLaporanPage extends StatefulWidget {
  const SuksesLaporanPage({super.key});

  @override
  State<SuksesLaporanPage> createState() => _SuksesLaporanPageState();
}

class _SuksesLaporanPageState extends State<SuksesLaporanPage> {
  @override
  void initState() {
    super.initState();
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
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 120,
                  color: Color(0xFF2ECC71),
                ),
                SizedBox(height: 16),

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