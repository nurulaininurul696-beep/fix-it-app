import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class RekapLaporanPage extends StatefulWidget {
  const RekapLaporanPage({super.key});

  @override
  State<RekapLaporanPage> createState() => _RekapLaporanPageState();
}

class _RekapLaporanPageState extends State<RekapLaporanPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Fungsi navigasi kembali aman agar tidak layar putih
  void _handleBackNavigation() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      // Jika stack halaman kosong, langsung buka Dashboard Admin
      // Pastikan nama route '/dashboard' atau '/dashboard_admin' sesuai dengan main.dart kamu
      Navigator.pushReplacementNamed(context, '/dashboard');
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
              // AREA HEADER & SEARCH BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row Back Button & Judul Halaman
                    Row(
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
                        const Text(
                          'Rekap Laporan Selesai',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A3E68),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Search Bar "Cari Laporan"
                    Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2F6),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) {
                                setState(() {
                                  _searchQuery = val.toLowerCase();
                                });
                              },
                              decoration: const InputDecoration(
                                hintText: 'Cari Laporan',
                                hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          const Icon(Icons.search, color: Colors.black54, size: 22),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Sub-label Histori
                    const Text(
                      'Log Histori Perbaikan Kampus:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // AREA LIST REKAPAN REALTIME DARI FIREBASE
              Expanded(
                child: StreamBuilder<DatabaseEvent>(
                  stream: FirebaseDatabase.instance.ref().child('laporan').onValue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Color(0xFF1A3E68)),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Error memuat data: ${snapshot.error}'),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
                      return const Center(
                        child: Text('Belum ada rekap laporan selesai', style: TextStyle(color: Colors.grey)),
                      );
                    }

                    // Ambil data dari Firebase dan filter hanya status "Selesai"
                    Map<dynamic, dynamic> dataMap = Map<dynamic, dynamic>.from(snapshot.data!.snapshot.value as Map);
                    List<Map<dynamic, dynamic>> listSelesai = [];

                    dataMap.forEach((key, value) {
                      if (value is Map) {
                        Map<dynamic, dynamic> item = Map<dynamic, dynamic>.from(value);
                        item['key'] = key;

                        String status = (item['status'] ?? '').toString().trim().toLowerCase();
                        if (status == 'selesai') {
                          // Filter berdasarkan input kata kunci di Search Bar
                          String namaFasilitas = (item['namaFasilitas'] ?? item['judul'] ?? '').toString().toLowerCase();
                          String lokasi = (item['lokasiRuangan'] ?? item['ruangan'] ?? item['lokasi'] ?? '').toString().toLowerCase();
                          String pelapor = (item['namaPelapor'] ?? item['pelapor'] ?? '').toString().toLowerCase();
                          String teknisi = (item['namaTeknisi'] ?? item['teknisi'] ?? '').toString().toLowerCase();

                          if (_searchQuery.isEmpty ||
                              namaFasilitas.contains(_searchQuery) ||
                              lokasi.contains(_searchQuery) ||
                              pelapor.contains(_searchQuery) ||
                              teknisi.contains(_searchQuery)) {
                            listSelesai.add(item);
                          }
                        }
                      }
                    });

                    if (listSelesai.isEmpty) {
                      return const Center(
                        child: Text('Belum ada laporan berstatus Selesai', style: TextStyle(color: Colors.grey)),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      itemCount: listSelesai.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        var item = listSelesai[index];

                        String judul = item['namaFasilitas'] ?? item['judul'] ?? 'Laporan Tanpa Nama';
                        String ruangan = item['lokasiRuangan'] ?? item['ruangan'] ?? item['lokasi'] ?? 'Lokasi -';
                        String pelapor = item['namaPelapor'] ?? item['pelapor'] ?? 'Mahasiswa';
                        String namaTeknisi = item['namaTeknisi'] ?? 'Teknisi';
                        String keahlian = item['keahlianTeknisi'] ?? item['keahlian'] ?? 'Teknisi Umum';

                        String initials = namaTeknisi.trim().isNotEmpty ? namaTeknisi.trim()[0].toUpperCase() : 'T';

                        return _buildRekapCard(
                          judul: judul,
                          ruangan: ruangan,
                          pelapor: pelapor,
                          initials: initials,
                          namaTeknisi: namaTeknisi,
                          keahlian: keahlian,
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

  // Helper Widget Kustom untuk Kartu Histori
  Widget _buildRekapCard({
    required String judul,
    required String ruangan,
    required String pelapor,
    required String initials,
    required String namaTeknisi,
    required String keahlian,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Judul & Badge Selesai Hijau
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check, size: 14, color: Color(0xFF22C55E)),
                    SizedBox(width: 4),
                    Text(
                      'Selesai',
                      style: TextStyle(
                        color: Color(0xFF22C55E),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Detail Ruangan & Pelapor
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.black87),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  ruangan,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.person, size: 16, color: Colors.black87),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Pelapor: $pelapor',
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Garis Pembatas Tipis
          const Divider(color: Color(0xFFE2E8F0), thickness: 1),
          const SizedBox(height: 8),

          // Baris Info Teknisi & Badge Solusi Tuntas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFF1A3E68),
                    child: Text(
                      initials,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        namaTeknisi,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      Text(
                        keahlian,
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Solusi Tuntas',
                  style: TextStyle(
                    color: Color(0xFF0284C7),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}