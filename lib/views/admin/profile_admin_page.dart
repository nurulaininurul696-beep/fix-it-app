import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class ProfileAdminPage extends StatefulWidget {
  const ProfileAdminPage({super.key});

  @override
  State<ProfileAdminPage> createState() => _ProfileAdminPageState();
}

class _ProfileAdminPageState extends State<ProfileAdminPage> {
  // PERBAIKAN 1: Mengubah tipe menjadi dynamic agar bisa membaca integer dari Firebase
  Map<String, dynamic> _adminData = {
    'nama': 'Loading...',
    'nip': 'Loading...',
    'jabatan': 'Loading...',
    'otoritas': 'Loading...',
    'email': 'Loading...',
  };

  @override
  void initState() {
    super.initState();
    _fetchAdminProfile();
  }

  // Ambil data profile admin berdasarkan UID yang aktif saat ini
  void _fetchAdminProfile() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference userRef = FirebaseDatabase.instance.ref().child('users').child(user.uid);
        DataSnapshot snapshot = await userRef.get();

        if (snapshot.exists) {
          Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
          setState(() {
            // PERBAIKAN 2: Menambahkan fungsi .toString() agar konversi dari int ke String aman
            _adminData = {
              'nama': (data['nama'] ?? data['Nama'] ?? '-').toString(),
              'nip': (data['nip'] ?? data['NIP'] ?? '-').toString(),
              'jabatan': (data['jabatan'] ?? data['Jabatan'] ?? '-').toString(),
              'otoritas': (data['otoritas'] ?? data['Otoritas'] ?? '-').toString(),
              'email': (data['email'] ?? user.email ?? '-').toString(),
            };
          });
        }
      }
    } catch (e) {
      debugPrint("❌ Gagal mengambil profile admin: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // TOP BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.chevron_left, size: 32, color: Colors.black),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  children: [
                    // FOTO PROFIL & BADGE ADMIN
                    const Icon(
                      Icons.account_circle,
                      size: 130,
                      color: Colors.black,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _adminData['nama']!,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A3E68),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: const Text(
                        'Admin',
                        style: TextStyle(
                          color: Color(0xFF1A3E68),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // DETAIL DATA INFORMASI PROFIL
                    _buildRowInfo('Nama', ': ${_adminData['nama']}'),
                    _buildRowInfo('NIP', ': ${_adminData['nip']}'),
                    _buildRowInfo('Jabatan', ': ${_adminData['jabatan']}'),
                    _buildRowInfo('Otoritas', ': ${_adminData['otoritas']}'),
                    _buildRowInfo('Email', ': ${_adminData['email']}'),

                    const SizedBox(height: 60),

                    // TOMBOL MANAJEMEN AKUN
                    SizedBox(
                      width: 220,
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A84B4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, '/manajemen_akun');
                        },
                        child: const Text(
                          'Manajemen Akun',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // TOMBOL LOGOUT
                    SizedBox(
                      width: 140,
                      height: 42,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE52424),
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
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRowInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}