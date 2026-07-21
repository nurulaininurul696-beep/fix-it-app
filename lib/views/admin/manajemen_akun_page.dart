import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ManajemenAkunPage extends StatefulWidget {
  const ManajemenAkunPage({super.key});

  @override
  State<ManajemenAkunPage> createState() => _ManajemenAkunPageState();
}

class _ManajemenAkunPageState extends State<ManajemenAkunPage> {
  String _activeTab = 'mahasiswa';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleBackNavigation() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/dashboard_admin');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackNavigation();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // AREA HEADER & TAB SWITCH
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        IconButton(
                          alignment: Alignment.centerLeft,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.arrow_back,
                            size: 26,
                            color: Colors.black,
                          ),
                          onPressed: _handleBackNavigation,
                        ),
                        const SizedBox(width: 16),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Manajemen Akun',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A3E68),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Otoritas Monitoring Log User Sistem',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // SWITCH TAB BAR (Mahasiswa vs Teknisi)
                    Container(
                      width: double.infinity,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9E2EC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _activeTab = 'mahasiswa';
                                  _searchController.clear();
                                  _searchQuery = "";
                                });
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _activeTab == 'mahasiswa'
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Mahasiswa',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: _activeTab == 'mahasiswa'
                                        ? const Color(0xFF1A3E68)
                                        : const Color(0xFF486581),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _activeTab = 'teknisi';
                                  _searchController.clear();
                                  _searchQuery = "";
                                });
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _activeTab == 'teknisi'
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Teknisi',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: _activeTab == 'teknisi'
                                        ? const Color(0xFF1A3E68)
                                        : const Color(0xFF486581),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // SEARCH BAR
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value.toLowerCase();
                                });
                              },
                              decoration: InputDecoration(
                                hintText: _activeTab == 'mahasiswa'
                                    ? 'Cari Nama Mahasiswa atau NIM....'
                                    : 'Cari Nama Petugas....',
                                hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          _searchQuery.isNotEmpty
                              ? GestureDetector(
                            onTap: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = "";
                              });
                            },
                            child: const Icon(Icons.clear, color: Colors.black54, size: 20),
                          )
                              : const Icon(Icons.search, color: Colors.black54, size: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // AREA DAFTAR KONTEN SINKRON FIREBASE
              Expanded(
                child: StreamBuilder<DatabaseEvent>(
                  stream: FirebaseDatabase.instance.ref().child('users').onValue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Color(0xFF1A3E68)),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Terjadi kesalahan: ${snapshot.error}'),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
                      return const Center(
                        child: Text('Belum ada data user terdaftar', style: TextStyle(color: Colors.grey)),
                      );
                    }

                    Map<dynamic, dynamic> usersMap = Map<dynamic, dynamic>.from(snapshot.data!.snapshot.value as Map);
                    List<Map<String, String>> filteredList = [];

                    usersMap.forEach((key, value) {
                      if (value is Map) {
                        Map<dynamic, dynamic> user = Map<dynamic, dynamic>.from(value);

                        // Pengecekan status login
                        bool hasLoggedIn = (user['hasLoggedIn'] == true) || (user['lastLogin'] != null);

                        // Pengecekan Role
                        String role = (user['role'] ?? '').toString().toLowerCase();

                        if (hasLoggedIn && role == _activeTab) {
                          // Konversi aman .toString() untuk menghindari crash akibat tipe data int
                          String name = (user['name'] ?? user['nama'] ?? 'Tanpa Nama').toString();
                          String email = (user['email'] ?? '-').toString();
                          String nim = (user['nim'] ?? '').toString();
                          String spesialisasi = (user['spesialisasi'] ?? user['keahlian'] ?? '').toString();

                          String subText = _activeTab == 'mahasiswa'
                              ? 'NIM: ${nim.isNotEmpty ? nim : '-'}'
                              : 'Spesialisasi: ${spesialisasi.isNotEmpty ? spesialisasi : 'Teknisi Umum'}';

                          // Filtering Search
                          String nameLower = name.toLowerCase();
                          String subTextLower = subText.toLowerCase();
                          String emailLower = email.toLowerCase();

                          if (_searchQuery.isEmpty ||
                              nameLower.contains(_searchQuery) ||
                              subTextLower.contains(_searchQuery) ||
                              emailLower.contains(_searchQuery)) {
                            filteredList.add({
                              'name': name,
                              'subText': subText,
                              'email': email,
                            });
                          }
                        }
                      }
                    });

                    if (filteredList.isEmpty) {
                      return const Center(
                        child: Text(
                          'Data tidak ditemukan atau belum ada yang aktif login',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        return _buildUserLogCard(
                          name: item['name']!,
                          subText: item['subText']!,
                          email: item['email']!,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserLogCard({
    required String name,
    required String subText,
    required String email,
  }) {
    String avatarLetter = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF1A3E68),
            child: Text(
              avatarLetter,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subText,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF1A3E68),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'SSO Match',
              style: TextStyle(
                color: Color(0xFF22C55E),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}