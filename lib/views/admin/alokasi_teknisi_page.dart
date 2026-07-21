import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class AlokasiTeknisiPage extends StatefulWidget {
  final Map<dynamic, dynamic>? laporan; // Menerima data laporan yang sedang dialokasikan

  const AlokasiTeknisiPage({super.key, this.laporan});

  @override
  State<AlokasiTeknisiPage> createState() => _AlokasiTeknisiPageState();
}

class _AlokasiTeknisiPageState extends State<AlokasiTeknisiPage> {
  String? _selectedTeknisiUid;
  String? _selectedTeknisiNama;

  List<Map<String, dynamic>> _daftarTeknisi = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchTeknisiAndTaskCount();
  }

  /// Membaca akun teknisi dan menghitung laporan aktif yang ditangani
  Future<void> _fetchTeknisiAndTaskCount() async {
    try {
      final DatabaseReference db = FirebaseDatabase.instance.ref();

      // 1. Ambil daftar user ber-role teknisi/petugas
      DataSnapshot snapshotUsers = await db.child('users').get();
      // 2. Ambil daftar seluruh laporan
      DataSnapshot snapshotLaporan = await db.child('laporan').get();

      Map<String, int> taskCountMap = {};

      // Hitung jumlah laporan aktif (status Di-plot atau Proses) per teknisi
      if (snapshotLaporan.exists && snapshotLaporan.value != null) {
        Map<dynamic, dynamic> laporanMap = snapshotLaporan.value as Map<dynamic, dynamic>;
        laporanMap.forEach((key, value) {
          String status = (value['status'] ?? '').toString();
          String teknisiUid = (value['teknisiUid'] ?? '').toString();

          if ((status == 'Di-plot' || status == 'Proses') && teknisiUid.isNotEmpty) {
            taskCountMap[teknisiUid] = (taskCountMap[teknisiUid] ?? 0) + 1;
          }
        });
      }

      List<Map<String, dynamic>> tempTeknisiList = [];

      if (snapshotUsers.exists && snapshotUsers.value != null) {
        Map<dynamic, dynamic> usersMap = snapshotUsers.value as Map<dynamic, dynamic>;

        usersMap.forEach((uid, userData) {
          String role = (userData['role'] ?? '').toString().toLowerCase();
          if (role == 'teknisi' || role == 'petugas') {
            int activeTasks = taskCountMap[uid] ?? 0;
            tempTeknisiList.add({
              'uid': uid.toString(),
              'nama': userData['nama'] ?? 'Teknisi',
              'spesialisasi': userData['spesialisasi'] ?? userData['keahlian'] ?? 'Teknisi Umum',
              'activeTasks': activeTasks,
              'isFull': activeTasks >= 2, // Batas maksimal 2 laporan
            });
          }
        });
      }

      setState(() {
        _daftarTeknisi = tempTeknisiList;
        _isLoading = false;

        // Otomatis pilih teknisi pertama yang belum penuh
        for (var teknisi in _daftarTeknisi) {
          if (!teknisi['isFull']) {
            _selectedTeknisiUid = teknisi['uid'];
            _selectedTeknisiNama = teknisi['nama'];
            break;
          }
        }
      });
    } catch (e) {
      debugPrint("❌ Error fetching teknisi: $e");
      setState(() => _isLoading = false);
    }
  }

  /// Mengirim tugas & mengubah status laporan di Firebase menjadi 'Di-plot'
  Future<void> _handleDispatch() async {
    if (_selectedTeknisiUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Silakan pilih teknisi terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      String? idLaporan = widget.laporan?['idLaporan'];

      if (idLaporan != null && idLaporan.isNotEmpty) {
        DatabaseReference laporanRef =
        FirebaseDatabase.instance.ref().child('laporan').child(idLaporan);

        await laporanRef.update({
          'status': 'Di-plot',
          'teknisiUid': _selectedTeknisiUid,
          'namaTeknisi': _selectedTeknisiNama,
          'alokasiTimestamp': ServerValue.timestamp,
        });
      }

      if (!mounted) return;
      Navigator.pushNamed(context, '/success_alokasi');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Gagal mengirim tugas: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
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
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Pilih Petugas',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A3E68),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 36),

                    const Text(
                      'Daftar Teknisi Siaga:',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.0),
                          child: CircularProgressIndicator(color: Color(0xFF1A3E68)),
                        ),
                      )
                    else if (_daftarTeknisi.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.0),
                          child: Text(
                            'Belum ada data teknisi terdaftar.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _daftarTeknisi.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = _daftarTeknisi[index];
                          int activeTasks = item['activeTasks'];
                          bool isFull = item['isFull'];

                          String statusText = '';
                          Color statusColor = Colors.green;

                          if (activeTasks == 0) {
                            statusText = 'Bebas Tugas (0 Antrean)';
                            statusColor = Colors.green;
                          } else if (activeTasks == 1) {
                            statusText = 'Sedang Bertugas (1 Tugas)';
                            statusColor = Colors.green;
                          } else {
                            statusText = 'Sibuk ($activeTasks Tugas Lain) - Penuh';
                            statusColor = Colors.amber;
                          }

                          return _buildTeknisiCard(
                            uid: item['uid'],
                            nama: '${item['nama']} (${item['spesialisasi']})',
                            statusText: statusText,
                            statusColor: statusColor,
                            isFull: isFull,
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),

            // Tombol Kirim Tugas
            Padding(
              padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 24.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4682B4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isSubmitting || _isLoading ? null : _handleDispatch,
                  child: _isSubmitting
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : const Text(
                    'Kirim Tugas (Dispatch)',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeknisiCard({
    required String uid,
    required String nama,
    required String statusText,
    required Color statusColor,
    required bool isFull,
  }) {
    bool isSelected = _selectedTeknisiUid == uid;

    return Opacity(
      opacity: isFull ? 0.5 : 1.0,
      child: InkWell(
        onTap: isFull
            ? null
            : () {
          setState(() {
            _selectedTeknisiUid = uid;
            _selectedTeknisiNama = nama.split(' (').first;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected && !isFull
                  ? const Color(0xFFCBD5E1)
                  : const Color(0xFFE2E8F0),
              width: isSelected && !isFull ? 1.5 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              isFull
                  ? const Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: Colors.black38,
              )
                  : Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.black87 : const Color(0xFFCBD5E1),
                    width: isSelected ? 5.5 : 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}