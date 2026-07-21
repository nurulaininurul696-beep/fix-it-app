import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
// Import halaman detail validasi
import 'package:fix_it/views/admin/detail_validasi_page.dart';

class DashboardAdminPage extends StatefulWidget {
  const DashboardAdminPage({super.key});

  @override
  State<DashboardAdminPage> createState() => _DashboardAdminPageState();
}

class _DashboardAdminPageState extends State<DashboardAdminPage> {
  String _selectedStatus = 'Masuk';
  String _adminName = 'Loading...';

  // Penampung data laporan riil dari Firebase Realtime Database
  List<Map<dynamic, dynamic>> _daftarLaporanFirebase = [];
  bool _isLoadingLaporan = true;

  @override
  void initState() {
    super.initState();
    _getAdminData();
    _fetchSemuaLaporan();
  }

  // Fungsi penentu warna titik berdasarkan data prioritas / urgensi
  Color _getUrgencyColor(String? urgensi) {
    String val = (urgensi ?? '').toLowerCase().trim();

    // Memeriksa LOW, non-urgent, rendah, biasa, atau 1/false
    if (val == 'low' ||
        val.contains('non') ||
        val.contains('rendah') ||
        val.contains('low') ||
        val.contains('biasa') ||
        val == '1' ||
        val == 'false') {
      return Colors.amber; // Kuning untuk LOW / Non-Urgent
    } else if (val.contains('sedang') || val.contains('medium') || val == '2') {
      return Colors.orange; // Oranye untuk Medium
    }

    return Colors.red; // Merah untuk HIGH / Urgent
  }

  // Fungsi untuk mengambil data profil admin dari Realtime Database
  void _getAdminData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference userRef = FirebaseDatabase.instance.ref().child('users').child(user.uid);
        DataSnapshot snapshot = await userRef.get();

        if (snapshot.exists) {
          Map<dynamic, dynamic> userData = snapshot.value as Map<dynamic, dynamic>;
          if (mounted) {
            setState(() {
              _adminName = userData['nama'] ?? 'Admin';
            });
          }
        }
      }
    } catch (e) {
      debugPrint("❌ Gagal mengambil nama admin: $e");
      if (mounted) {
        setState(() {
          _adminName = 'Admin';
        });
      }
    }
  }

  // Fungsi dinamis mengambil seluruh data laporan untuk dipantau Admin
  void _fetchSemuaLaporan() async {
    try {
      DatabaseReference laporanRef = FirebaseDatabase.instance.ref().child('laporan');
      DataSnapshot snapshot = await laporanRef.get();

      if (snapshot.exists) {
        List<Map<dynamic, dynamic>> tempLaporan = [];
        Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;

        data.forEach((key, value) {
          if (value is Map) {
            Map<dynamic, dynamic> item = Map<dynamic, dynamic>.from(value);
            item['idLaporan'] = item['idLaporan'] ?? key.toString();
            item['key'] = key.toString();
            tempLaporan.add(item);
          }
        });

        // Urutkan berdasarkan waktu laporan terbaru
        tempLaporan.sort((a, b) => (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));

        if (mounted) {
          setState(() {
            _daftarLaporanFirebase = tempLaporan;
            _isLoadingLaporan = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _daftarLaporanFirebase = [];
            _isLoadingLaporan = false;
          });
        }
      }
    } catch (e) {
      debugPrint("❌ Gagal mengambil semua laporan untuk admin: $e");
      if (mounted) {
        setState(() {
          _isLoadingLaporan = false;
        });
      }
    }
  }

  // Fungsi dinamis untuk menghitung jumlah laporan berdasarkan status dari Firebase
  int _hitungJumlah(String status) {
    return _daftarLaporanFirebase.where((laporan) {
      String currentStatus = laporan['status'] ?? 'Menunggu';

      // Sinkronisasi pemetaan status dari DB ke UI label admin
      if (status == 'Masuk') return currentStatus == 'Menunggu';
      if (status == 'Di-plot') return currentStatus == 'Di-plot';
      if (status == 'Proses') return currentStatus == 'Proses';
      if (status == 'Validasi') return currentStatus == 'Validasi';
      if (status == 'Selesai') return currentStatus == 'Selesai';
      return false;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    // Memfilter data laporan riil dari Firebase berdasarkan tombol status box yang aktif
    List<Map<dynamic, dynamic>> laporanTerfilter = _daftarLaporanFirebase.where((laporan) {
      String currentStatus = laporan['status'] ?? 'Menunggu';
      if (_selectedStatus == 'Masuk') return currentStatus == 'Menunggu';
      if (_selectedStatus == 'Di-plot') return currentStatus == 'Di-plot';
      if (_selectedStatus == 'Proses') return currentStatus == 'Proses';
      if (_selectedStatus == 'Validasi') return currentStatus == 'Validasi';
      if (_selectedStatus == 'Selesai') return currentStatus == 'Selesai';
      return false;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 35),

                    // Header dengan tanda > di sebelah kiri profil
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Dashboard Admin',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A3E68),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.pushNamed(context, '/profile_admin');
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.chevron_right, size: 26, color: Colors.grey.shade800),
                                const SizedBox(width: 2),
                                const Icon(Icons.account_circle_outlined, size: 30),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // Teks Selamat Datang
                    Text(
                      'Selamat Datang,\n$_adminName',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A3E68),
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(child: _buildKotakStatus('Masuk', Colors.red, 'Masuk', Colors.red)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildKotakStatus('Di-plot', Colors.amber, 'Di-plot', Colors.amber)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildKotakStatus('Proses', Colors.blue, 'Proses', Colors.blue)),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        const Spacer(flex: 1),
                        Expanded(child: _buildKotakStatus('Validasi', Colors.orange, 'Validasi', Colors.orange)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildKotakStatus('Selesai', Colors.green, 'Selesai', Colors.green)),
                        const Spacer(flex: 1),
                      ],
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'Daftar Laporan:',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),

                    if (_isLoadingLaporan)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.0),
                          child: CircularProgressIndicator(color: Color(0xFF1A3E68)),
                        ),
                      )
                    else if (laporanTerfilter.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40.0),
                          child: Text(
                            'Tidak ada data laporan dengan status "$_selectedStatus"',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: laporanTerfilter.length,
                        itemBuilder: (context, index) {
                          final item = laporanTerfilter[index];
                          return _buildCardLaporan(item);
                        },
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 24.0, top: 10.0),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4682B4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pushNamed(context, '/rekap_laporan');
                  },
                  child: const Text(
                    'Buka Rekap Laporan',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKotakStatus(String label, Color warnaAngka, String statusKey, Color warnaBorderAktif) {
    bool isSelected = _selectedStatus == statusKey;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedStatus = statusKey;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? warnaBorderAktif : Colors.grey.shade300,
            width: isSelected ? 2.2 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Text(
              '${_hitungJumlah(statusKey)}',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: warnaAngka),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardLaporan(Map<dynamic, dynamic> item) {
    String status = item['status'] ?? 'Menunggu';
    bool isMasuk = status == 'Menunggu';
    bool isSelesai = status == 'Selesai';

    // Mengutamakan key 'prioritas' (HIGH/LOW) dari DetailValidasiPage
    String urgensi = (
        item['prioritas'] ??
            item['urgensi'] ??
            item['urgency'] ??
            item['tingkatUrgensi'] ??
            item['tingkat_urgensi'] ??
            ''
    ).toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['namaFasilitas'] ?? '-',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1A3E68)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!isSelesai) ...[
                      const SizedBox(width: 6),
                      // TITIK INDIKATOR URGENSI DINAMIS
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _getUrgencyColor(urgensi),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item['lokasiRuangan'] ?? item['lokasi'] ?? '-',
                        style: const TextStyle(fontSize: 12, color: Colors.black87),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pelapor: ${item['namaPelapor'] ?? 'Mahasiswa'}',
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (!isMasuk) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.build, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Teknisi: ${item['namaTeknisi'] ?? 'Di-plot'}',
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          _buildTombolAksiStatus(status, item),
        ],
      ),
    );
  }

  Widget _buildTombolAksiStatus(String status, Map<dynamic, dynamic> item) {
    if (status == 'Menunggu') {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A3E68),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailValidasiPage(laporan: item),
            ),
          );
          _fetchSemuaLaporan();
        },
        child: const Text('Tinjau', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      );
    } else if (status == 'Validasi') {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () async {
          await Navigator.pushNamed(
            context,
            '/validasi_kerja',
            arguments: item['idLaporan'],
          );
          _fetchSemuaLaporan();
        },
        child: const Text('Validasi', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      );
    } else if (status == 'Di-plot') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFCC00),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'Menunggu teknisi',
          style: TextStyle(
            color: Colors.black,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else {
      Color warnaBadge = status == 'Proses' ? const Color(0xFF4682B4) : Colors.green;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: warnaBadge, borderRadius: BorderRadius.circular(8)),
        child: Text(
          status == 'Selesai' ? 'Selesai' : 'Diperbaiki',
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      );
    }
  }
}