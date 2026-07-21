import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class DashboardTeknisiPage extends StatefulWidget {
  const DashboardTeknisiPage({super.key});

  @override
  State<DashboardTeknisiPage> createState() => _DashboardTeknisiPageState();
}

class _DashboardTeknisiPageState extends State<DashboardTeknisiPage> {
  String _selectedStatus = 'Masuk';
  String _namaTeknisi = 'Loading...';

  List<Map<dynamic, dynamic>> _allLaporanTeknisi = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initDashboardData();
  }

  /// Memastikan data nama teknisi diambil terlebih dahulu sebelum membaca laporan
  Future<void> _initDashboardData() async {
    await _fetchNamaTeknisi();
    await _fetchLaporanTeknisi();
  }

  Future<void> _fetchNamaTeknisi() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference userRef = FirebaseDatabase.instance.ref().child('users').child(user.uid);
        DataSnapshot snapshot = await userRef.get();

        if (snapshot.exists) {
          Map<dynamic, dynamic> userData = snapshot.value as Map<dynamic, dynamic>;
          if (mounted) {
            setState(() {
              _namaTeknisi = userData['nama'] ?? 'Teknisi';
            });
          }
        }
      }
    } catch (e) {
      debugPrint("❌ Gagal mengambil nama teknisi: $e");
      if (mounted) {
        setState(() {
          _namaTeknisi = 'Teknisi';
        });
      }
    }
  }

  Future<void> _fetchLaporanTeknisi() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference laporanRef = FirebaseDatabase.instance.ref().child('laporan');

        // Membaca seluruh node laporan
        DataSnapshot snapshot = await laporanRef.get();

        if (snapshot.exists) {
          List<Map<dynamic, dynamic>> tempLaporan = [];
          Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;

          data.forEach((key, value) {
            if (value is Map) {
              Map<dynamic, dynamic> item = Map<dynamic, dynamic>.from(value);

              // PASTI KAN KEY FIREBASE TERSIMPAN KE 'idLaporan' DAN 'key'
              item['idLaporan'] = item['idLaporan'] ?? key.toString();
              item['key'] = key.toString();

              // Pengecekan fleksibel: Cocokkan berdasarkan UID atau Nama Teknisi
              String targetUid = (item['teknisiUid'] ?? item['idTeknisi'] ?? '').toString();
              String targetNama = (item['namaTeknisi'] ?? '').toString().toLowerCase();

              bool isMyTask = (targetUid == user.uid) ||
                  (targetNama.isNotEmpty && targetNama == _namaTeknisi.toLowerCase());

              if (isMyTask) {
                tempLaporan.add(item);
              }
            }
          });

          // Urutkan berdasarkan timestamp terbaru
          tempLaporan.sort((a, b) => (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));

          if (mounted) {
            setState(() {
              _allLaporanTeknisi = tempLaporan;
              _isLoading = false;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _allLaporanTeknisi = [];
              _isLoading = false;
            });
          }
        }
      }
    } catch (e) {
      debugPrint("❌ Gagal mengambil data laporan teknisi: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getCountForStatus(String statusCategory) {
    if (_isLoading) return '0';

    int count = 0;
    for (var laporan in _allLaporanTeknisi) {
      String currentStatus = laporan['status'] ?? '';

      if (statusCategory == 'Masuk' && currentStatus == 'Di-plot') {
        count++;
      } else if (statusCategory == 'Perbaikan' && currentStatus == 'Proses') {
        count++;
      } else if (statusCategory == 'Validasi' && currentStatus == 'Validasi') {
        count++;
      } else if (statusCategory == 'Selesai' && currentStatus == 'Selesai') {
        count++;
      }
    }
    return count.toString();
  }

  List<Map<dynamic, dynamic>> _getFilteredLaporan() {
    return _allLaporanTeknisi.where((laporan) {
      String currentStatus = laporan['status'] ?? '';
      if (_selectedStatus == 'Masuk') return currentStatus == 'Di-plot';
      if (_selectedStatus == 'Perbaikan') return currentStatus == 'Proses';
      if (_selectedStatus == 'Validasi') return currentStatus == 'Validasi';
      if (_selectedStatus == 'Selesai') return currentStatus == 'Selesai';
      return false;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Header Utama "Panel Pos Sarpras" dan Tombol Profil
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Panel Pos Sarpras',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A3E68),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, '/profile_teknisi');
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

              const SizedBox(height: 20),

              // Sub-header "Selamat Datang"
              Text(
                'Selamat Datang,\n$_namaTeknisi',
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
                  Expanded(child: _buildStatusBox('Masuk', _getCountForStatus('Masuk'), Colors.red, _selectedStatus == 'Masuk')),
                  const SizedBox(width: 10),
                  Expanded(child: _buildStatusBox('Perbaikan', _getCountForStatus('Perbaikan'), const Color(0xFF1A3E68), _selectedStatus == 'Perbaikan')),
                  const SizedBox(width: 10),
                  Expanded(child: _buildStatusBox('Validasi', _getCountForStatus('Validasi'), Colors.amber, _selectedStatus == 'Validasi')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Spacer(),
                  Expanded(child: _buildStatusBox('Selesai', _getCountForStatus('Selesai'), Colors.green, _selectedStatus == 'Selesai')),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 30),

              Text(
                _getSectionTitle(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _selectedStatus == 'Masuk' ? Colors.red : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 12),
              _buildFilteredReportList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBox(String title, String count, Color themeColor, bool isActive) {
    return GestureDetector(
      onTap: () => setState(() => _selectedStatus = title),
      child: Container(
        height: 75,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? themeColor : Colors.grey.shade300,
            width: isActive ? 2.2 : 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(count, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: themeColor)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  String _getSectionTitle() {
    switch (_selectedStatus) {
      case 'Masuk': return 'Perlu Validasi Segera:';
      case 'Perbaikan': return 'Daftar Perbaikan SARPRAS Aktif:';
      case 'Validasi': return 'Daftar Perbaikan Menunggu Validasi Admin:';
      case 'Selesai': return 'Daftar Perbaikan Selesai:';
      default: return 'Daftar Laporan:';
    }
  }

  Widget _buildFilteredReportList() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.0),
          child: CircularProgressIndicator(color: Color(0xFF1A3E68)),
        ),
      );
    }

    List<Map<dynamic, dynamic>> filteredList = _getFilteredLaporan();

    if (filteredList.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: Text(
            'Tidak ada data untuk status $_selectedStatus',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
        ),
      );
    }

    return Column(
      children: filteredList.map((laporan) {
        String namaPelapor = laporan['namaPelapor'] ?? 'Mahasiswa';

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
                    Text(
                      laporan['namaFasilitas'] ?? '-',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1A3E68)),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            laporan['lokasiRuangan'] ?? laporan['lokasi'] ?? '-',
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
                            'Pelapor: $namaPelapor',
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _buildActionButton(laporan),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionButton(Map<dynamic, dynamic> laporan) {
    if (_selectedStatus == 'Masuk') {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A3E68),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        onPressed: () async {
          await Navigator.pushNamed(
            context,
            '/review_keluhan',
            arguments: laporan,
          );
          _fetchLaporanTeknisi();
        },
        child: const Text('Periksa data →', style: TextStyle(color: Colors.white, fontSize: 12)),
      );
    } else if (_selectedStatus == 'Perbaikan') {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A3E68),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () async {
          await Navigator.pushNamed(
            context,
            '/update_laporan_selesai',
            arguments: laporan,
          );
          _fetchLaporanTeknisi();
        },
        child: const Text('Update Laporan', style: TextStyle(color: Colors.white, fontSize: 12)),
      );
    } else if (_selectedStatus == 'Validasi') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(8)),
        child: const Text('Menunggu', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)),
        child: const Text('Selesai', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      );
    }
  }
}