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
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD3F4EE),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
                    style: TextStyle(color: Color(0xFF003366)),
                  ),
                  TextSpan(
                    text: '.',
                    style: TextStyle(color: Color(0xFF5BA4BF)),
                  ),
                  TextSpan(
                    text: 'It',
                    style: TextStyle(color: Color(0xFF4682B4)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'E-Reporting Sarpras Universitas',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF003366),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}