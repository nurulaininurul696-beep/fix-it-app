import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class ProfileMhsPage extends StatefulWidget {
  const ProfileMhsPage({super.key});

  @override
  State<ProfileMhsPage> createState() => _ProfileMhsPageState();
}

class _ProfileMhsPageState extends State<ProfileMhsPage> {
  // Map penampung data awal profil mahasiswa sebelum dimuat dari Firebase
  Map<String, dynamic> _mhsData = {
    'nama': 'Loading...',
    'nim': 'Loading...',
    'prodi': 'Loading...',
    'fakultas': 'Loading...',
    'angkatan': 'Loading...',
    'email': 'Loading...',
  };

  @override
  void initState() {
    super.initState();
    _fetchMhsProfile();
  }

  // Fungsi mengambil seluruh detail data mahasiswa dari node users/$uid
  void _fetchMhsProfile() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference userRef = FirebaseDatabase.instance.ref().child('users').child(user.uid);
        DataSnapshot snapshot = await userRef.get();

        if (snapshot.exists) {
          Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
          setState(() {
            _mhsData = {
              'nama': (data['nama'] ?? data['Nama'] ?? '-').toString(),
              'nim': (data['nim'] ?? data['NIM'] ?? data['NIm'] ?? '-').toString(),
              // PERBAIKAN: Menambahkan data['program studi'] agar sesuai dengan key di Firebase kamu
              'prodi': (data['program studi'] ?? data['prodi'] ?? data['program_studi'] ?? data['programStudi'] ?? data['Prodi'] ?? '-').toString(),
              'fakultas': (data['fakultas'] ?? data['Fakultas'] ?? '-').toString(),
              'angkatan': (data['angkatan'] ?? data['Angkatan'] ?? '-').toString(),
              'email': (data['email'] ?? user.email ?? '-').toString(),
            };
          });
        } else {
          debugPrint("❌ Node users/${user.uid} tidak ditemukan di Firebase");
          setState(() {
            _mhsData.updateAll((key, value) => 'Data tidak ditemukan');
          });
        }
      }
    } catch (e) {
      debugPrint("❌ Gagal mengambil profile mahasiswa: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HEADER (Tombol Back)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(50),
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      size: 22,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 2. FOTO PROFIL & NAMA UTAMA (Dinamis)
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.account_circle,
                      size: 120,
                      color: Colors.black,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _mhsData['nama']!,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A3E68),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0x1A1A3E68),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0x331A3E68)),
                      ),
                      child: const Text(
                        'Mahasiswa',
                        style: TextStyle(
                          color: Color(0xFF1A3E68),
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // 3. DETAIL DATA DIRI
              _buildProfileRow('Nama', _mhsData['nama']!),
              _buildProfileRow('NIM', _mhsData['nim']!),
              _buildProfileRow('Program Studi', _mhsData['prodi']!),
              _buildProfileRow('Fakultas', _mhsData['fakultas']!),
              _buildProfileRow('Angkatan', _mhsData['angkatan']!),
              _buildProfileRow('Email', _mhsData['email']!),

              const SizedBox(height: 64),

              // 4. TOMBOL LOGOUT
              Center(
                child: SizedBox(
                  width: 160,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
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
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}