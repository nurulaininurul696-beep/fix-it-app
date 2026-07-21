import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ReviewKeluhanPage extends StatefulWidget {
  const ReviewKeluhanPage({super.key});

  @override
  State<ReviewKeluhanPage> createState() => _ReviewKeluhanPageState();
}

class _ReviewKeluhanPageState extends State<ReviewKeluhanPage> {
  bool _isUpdating = false;

  Future<void> _mulaiProsesPerbaikan(Map<dynamic, dynamic> laporan) async {
    setState(() => _isUpdating = true);

    try {
      String? idLaporan = laporan['idLaporan'] ?? laporan['key'] ?? laporan['id'];

      if (idLaporan != null && idLaporan.isNotEmpty) {
        DatabaseReference laporanRef =
        FirebaseDatabase.instance.ref().child('laporan').child(idLaporan);

        await laporanRef.update({
          'status': 'Proses',
          'prosesTimestamp': ServerValue.timestamp,
        });
      }

      if (!mounted) return;
      Navigator.pushNamed(
        context,
        '/layar_kerja_update',
        arguments: laporan,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal memperbarui status: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<dynamic, dynamic> laporan =
    (args is Map<dynamic, dynamic>) ? args : {};

    // 1. Ambil Nama Pelapor (Aman dari Null)
    String namaPelapor = (laporan['namaPelapor'] ?? laporan['pelapor'] ?? 'Mahasiswa').toString();

    // 2. Ambil Langsung dari key 'kondisiKerusakan' Firebase (Aman dari Null & Type Mismatch)
    String keluhanText = (laporan['kondisiKerusakan'] ??
        laporan['deskripsiKerusakan'] ??
        laporan['ciriKerusakan'] ??
        laporan['kondisi'] ??
        laporan['deskripsiKeluhan'] ??
        laporan['deskripsi'] ??
        laporan['keluhan'] ??
        'Tidak ada deskripsi keluhan.').toString();

    // 3. Ambil Foto Kerusakan (Aman dari Null)
    String? fotoData = (laporan['fotoKerusakan'] ??
        laporan['fotoUrl'] ??
        laporan['imageUrl'] ??
        laporan['foto'] ??
        laporan['image'])?.toString();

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
                    'Review Keluhan',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A3E68),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Area Foto Lampiran Kerusakan
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(
                          minHeight: 180,
                          maxHeight: 320,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: _buildImageWidget(fotoData),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Card Informasi Pelapor & Detail Keluhan
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(fontSize: 13, color: Colors.black87),
                                children: [
                                  const TextSpan(
                                    text: 'Nama Pelapor: ',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(text: '$namaPelapor (Mahasiswa)'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Keluhan: $keluhanText',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Tombol Proses Perbaikan
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE67E22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isUpdating ? null : () => _mulaiProsesPerbaikan(laporan),
                  child: _isUpdating
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    'Proses Perbaikan',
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

  /// Helper untuk merender gambar baik dari URL maupun String Base64
  Widget _buildImageWidget(String? fotoData) {
    if (fotoData == null || fotoData.trim().isEmpty) {
      return _buildPlaceholderFoto();
    }

    // Jika foto disimpan dalam bentuk URL (http/https)
    if (fotoData.startsWith('http://') || fotoData.startsWith('https://')) {
      return Image.network(
        fotoData,
        fit: BoxFit.contain, // Menyesuaikan ukuran asli tanpa terpotong
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderFoto(),
      );
    }

    // Jika foto disimpan dalam bentuk String Base64
    try {
      String cleanBase64 = fotoData;
      if (fotoData.contains(',')) {
        cleanBase64 = fotoData.split(',').last;
      }
      return Image.memory(
        base64Decode(cleanBase64.trim()),
        fit: BoxFit.contain, // Menyesuaikan ukuran asli tanpa terpotong
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderFoto(),
      );
    } catch (e) {
      return _buildPlaceholderFoto();
    }
  }

  Widget _buildPlaceholderFoto() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.camera_alt_outlined, size: 36, color: Colors.black54),
        SizedBox(height: 8),
        Text(
          '[Foto Lampiran Kerusakan]',
          style: TextStyle(
            fontSize: 13,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}