import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class DashboardMhsPage extends StatefulWidget {
  const DashboardMhsPage({super.key});

  @override
  State<DashboardMhsPage> createState() => _DashboardMhsPageState();
}

class _DashboardMhsPageState extends State<DashboardMhsPage> {
  String _namaMahasiswa = 'Loading...';

  // Memisahkan list menjadi dua
  List<Map<dynamic, dynamic>> _laporanSaya = [];
  List<Map<dynamic, dynamic>> _laporanOrangLain = [];

  bool _isLoadingLaporan = true;

  @override
  void initState() {
    super.initState();
    _fetchNamaMahasiswa();
    _fetchSemuaLaporan();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fetchSemuaLaporan();
  }

  void _fetchNamaMahasiswa() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference userRef = FirebaseDatabase.instance.ref().child('users').child(user.uid);
        DataSnapshot snapshot = await userRef.get();
        if (snapshot.exists) {
          Map<dynamic, dynamic> userData = snapshot.value as Map<dynamic, dynamic>;
          setState(() {
            _namaMahasiswa = (userData['nama'] ?? userData['Nama'] ?? 'Mahasiswa').toString();
          });
        }
      }
    } catch (e) {
      setState(() { _namaMahasiswa = 'Mahasiswa'; });
    }
  }

  // Mengambil semua data lalu memfilternya di aplikasi
  void _fetchSemuaLaporan() async {
    setState(() => _isLoadingLaporan = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;
      DatabaseReference laporanRef = FirebaseDatabase.instance.ref().child('laporan');
      DataSnapshot snapshot = await laporanRef.get();

      if (snapshot.exists) {
        List<Map<dynamic, dynamic>> tempSaya = [];
        List<Map<dynamic, dynamic>> tempLain = [];
        Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;

        data.forEach((key, value) {
          if (value['idMahasiswa'] == user?.uid) {
            tempSaya.add(value as Map<dynamic, dynamic>);
          } else {
            tempLain.add(value as Map<dynamic, dynamic>);
          }
        });

        tempSaya.sort((a, b) => (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));
        tempLain.sort((a, b) => (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));

        setState(() {
          _laporanSaya = tempSaya;
          _laporanOrangLain = tempLain;
          _isLoadingLaporan = false;
        });
      } else {
        setState(() {
          _laporanSaya = [];
          _laporanOrangLain = [];
          _isLoadingLaporan = false;
        });
      }
    } catch (e) {
      debugPrint("❌ Gagal: $e");
      setState(() => _isLoadingLaporan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 8.0),
              child: Row(
                children: [
                  const Text('Dashboard Mhs', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A3E68))),
                  const Spacer(),
                  InkWell(
                    onTap: () async {
                      await Navigator.pushNamed(context, '/profile_mhs');
                      _fetchNamaMahasiswa();
                    },
                    child: const Row(children: [Icon(Icons.arrow_forward_ios, size: 16), SizedBox(width: 4), Icon(Icons.account_circle_outlined, size: 28)]),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFFF1F5F9), thickness: 2),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const Text('Selamat Datang,', style: TextStyle(fontSize: 14, color: Color (0xFF1A3E68))),
                    Text(_namaMahasiswa, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A3E68))),
                    const SizedBox(height: 32),

                    // SECTION: LAPORAN SAYA
                    if (_laporanSaya.isNotEmpty) ...[
                      const Text('Daftar Laporan Anda:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red)),
                      const SizedBox(height: 16),
                      ..._laporanSaya.map((laporan) => _buildRepairCard(laporan)),
                      const SizedBox(height: 24),
                    ],

                    // SECTION: LAPORAN SARPRAS AKTIF (ORANG LAIN)
                    const Text('Daftar Perbaikan SARPRAS:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                    const SizedBox(height: 16),

                    if (_isLoadingLaporan)
                      const Padding(padding: EdgeInsets.symmetric(vertical: 20.0), child: CircularProgressIndicator(color: Color(0xFF5BA4BF)))
                    else if (_laporanOrangLain.isEmpty)
                      const Padding(padding: EdgeInsets.symmetric(vertical: 20.0), child: Text('Tidak ada laporan lain.', style: TextStyle(color: Colors.grey)))
                    else
                      ..._laporanOrangLain.map((laporan) => _buildRepairCard(laporan)),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5BA4BF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            onPressed: () async {
              await Navigator.pushNamed(context, '/buat_laporan');
              _fetchSemuaLaporan();
            },
            child: const Text('+ Buat Laporan Kerusakan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildRepairCard(Map<dynamic, dynamic> laporan) {
    String status = laporan['status'] ?? 'Menunggu';
    Color badgeColor = status == 'Selesai' ? const Color(0xFFD1FAE5) : (status == 'Proses' ? const Color(0xFFFEF3C7) : const Color(0xFFFEE2E2));
    Color textColor = status == 'Selesai' ? Colors.green.shade700 : (status == 'Proses' ? Colors.amber.shade900 : Colors.red);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(laporan['namaFasilitas'] ?? '-', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(children: [const Icon(Icons.location_on, size: 16, color: Colors.grey), const SizedBox(width: 4), Expanded(child: Text(laporan['lokasiRuangan'] ?? '-', style: const TextStyle(fontSize: 12, color: Colors.grey), overflow: TextOverflow.ellipsis))]),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(10)),
            child: Text(status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor)),
          ),
        ],
      ),
    );
  }
} 