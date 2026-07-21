import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class ProfileTeknisiPage extends StatefulWidget {
  const ProfileTeknisiPage({super.key});

  @override
  State<ProfileTeknisiPage> createState() => _ProfileTeknisiPageState();
}

class _ProfileTeknisiPageState extends State<ProfileTeknisiPage> {
  // Map penampung data awal sebelum dimuat dari Firebase
  Map<String, String> _teknisiData = {
    'nama': 'Loading...',
    'spesialisasi': 'Loading...',
    'email': 'Loading...',
  };

  @override
  void initState() {
    super.initState();
    _fetchTeknisiProfile();
  }

  // Fungsi mengambil data teknisi dari node users/$uid
  void _fetchTeknisiProfile() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference userRef = FirebaseDatabase.instance.ref().child('users').child(user.uid);
        DataSnapshot snapshot = await userRef.get();

        if (snapshot.exists) {
          Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
          setState(() {
            _teknisiData = {
              'nama': data['nama'] ?? '-',
              'spesialisasi': data['spesialisasi'] ?? data['keahlian'] ?? '-',
              'email': data['email'] ?? user.email ?? '-',
            };
          });
        }
      }
    } catch (e) {
      debugPrint("❌ Gagal mengambil profile teknisi: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOMBOL BACK BERFUNGSI
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 24,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 30),

              // 2. FOTO PROFIL BESAR & BADGE TEKNISI (Dinamis)
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.account_circle,
                      size: 130,
                      color: Colors.black,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _teknisiData['nama']!,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Georgia',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blueGrey.shade200, width: 0.5),
                      ),
                      child: const Text(
                        'Teknisi',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1A3E68),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // 3. DETAIL DATA DIRI TEKNISI (Dinamis dari database)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(1.2),
                    1: FlexColumnWidth(2.8),
                  },
                  children: [
                    _buildProfileRow('Nama', ': ${_teknisiData['nama']}'),
                    _buildProfileRow('Spesialisasi', ': ${_teknisiData['spesialisasi']}'),
                    _buildProfileRow('Email', ': ${_teknisiData['email']}'),
                  ],
                ),
              ),

              const Spacer(),

              // 4. TOMBOL LOGOUT (Aman dari peringatan async gaps)
              Center(
                child: SizedBox(
                  width: 160,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE52525),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      await FirebaseAuth.instance.signOut();
                      navigator.pushNamedAndRemoveUntil(
                        '/splash',
                            (route) => false,
                      );
                    },
                    child: const Text(
                      'Logout',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Georgia',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  TableRow _buildProfileRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontFamily: 'Georgia',
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontFamily: 'Georgia',
            ),
          ),
        ),
      ],
    );
  }
}