import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class LayarKerjaUpdatePage extends StatefulWidget {
  const LayarKerjaUpdatePage({super.key});

  @override
  State<LayarKerjaUpdatePage> createState() => _LayarKerjaUpdatePageState();
}

class _LayarKerjaUpdatePageState extends State<LayarKerjaUpdatePage> {
  final TextEditingController _namaBarangController = TextEditingController();
  final TextEditingController _kondisiTerkiniController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Membaca data yang dikirim dari ReviewKeluhanPage
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<dynamic, dynamic>) {
      if (_namaBarangController.text.isEmpty) {
        _namaBarangController.text = args['namaFasilitas'] ?? args['namaBarang'] ?? '';
      }
    }
  }

  @override
  void dispose() {
    _namaBarangController.dispose();
    _kondisiTerkiniController.dispose();
    super.dispose();
  }

  Future<void> _updateLaporan(Map<dynamic, dynamic> laporan) async {
    String kondisiTerkini = _kondisiTerkiniController.text.trim();

    if (kondisiTerkini.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Harap isi kondisi terkini terlebih dahulu.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      String? idLaporan = laporan['idLaporan'] ?? laporan['key'] ?? laporan['id'];

      if (idLaporan != null && idLaporan.isNotEmpty) {
        DatabaseReference laporanRef =
        FirebaseDatabase.instance.ref().child('laporan').child(idLaporan);

        // Update status ke 'Proses' & simpan kondisi terkini
        await laporanRef.update({
          'status': 'Proses',
          'kondisiTerkini': kondisiTerkini,
          'namaFasilitas': _namaBarangController.text.trim(),
          'prosesTimestamp': ServerValue.timestamp,
        });

        if (!mounted) return;

        // Navigasi ke halaman Success
        Navigator.pushReplacementNamed(context, '/success_screen');
      } else {
        throw Exception("ID Laporan tidak ditemukan");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal memperbarui laporan: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<dynamic, dynamic> laporan =
    (args is Map<dynamic, dynamic>) ? args : {};

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, size: 28, color: Colors.black),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Layar Kerja Update',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A3E68),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Form Input: Nama Barang / Fasilitas (Read Only)
              const Text(
                'Nama Barang / Fasilitas',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _namaBarangController,
                readOnly: true, // Mencegah user mengetik/mengedit
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'AC Split Sharp',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC), // Warna latar abu-abu soft
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Form Input: Kondisi Terkini
              const Text(
                'Kondisi Terkini',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _kondisiTerkiniController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Dalam Proses Reparasi Kompresor',
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),

              const Spacer(),

              // Tombol Update Laporan
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF003B73),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isSubmitting ? null : () => _updateLaporan(laporan),
                  child: _isSubmitting
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    'Update Laporan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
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