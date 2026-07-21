import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ValidasiKerjaPage extends StatefulWidget {
  final String? idLaporan;
  final Map<dynamic, dynamic>? laporan;

  const ValidasiKerjaPage({super.key, this.idLaporan, this.laporan});

  @override
  State<ValidasiKerjaPage> createState() => _ValidasiKerjaPageState();
}

class _ValidasiKerjaPageState extends State<ValidasiKerjaPage> {
  Map<dynamic, dynamic>? _dataLaporan;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDataLaporan();
  }

  // Ambil data laporan lengkap dari Firebase / ModalRoute Arguments
  Future<void> _loadDataLaporan() async {
    // 1. Jika dikirim langsung via constructor widget
    if (widget.laporan != null) {
      setState(() {
        _dataLaporan = widget.laporan;
        _isLoading = false;
      });
      return;
    }

    // 2. Ambil dari idLaporan atau ModalRoute arguments jika dikirim via pushNamed
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      String? targetId = widget.idLaporan;

      final args = ModalRoute.of(context)?.settings.arguments;
      if (targetId == null && args is String) {
        targetId = args;
      } else if (args is Map) {
        setState(() {
          _dataLaporan = Map<dynamic, dynamic>.from(args);
          _isLoading = false;
        });
        return;
      }

      if (targetId != null && targetId.isNotEmpty) {
        await _fetchFromFirebase(targetId);
      } else {
        setState(() => _isLoading = false);
      }
    });
  }

  Future<void> _fetchFromFirebase(String idLaporan) async {
    try {
      DataSnapshot snapshot = await FirebaseDatabase.instance
          .ref()
          .child('laporan')
          .child(idLaporan)
          .get();

      if (snapshot.exists && snapshot.value is Map) {
        Map<dynamic, dynamic> data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        data['idLaporan'] = idLaporan;
        setState(() {
          _dataLaporan = data;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Gagal mengambil data laporan: $e");
      setState(() => _isLoading = false);
    }
  }

  // Helper untuk merender gambar (Mendukung Network URL, Base64 String, dan Local File)
  Widget _buildGambar(String? srcData, String placeholderTitle, String fallbackSubtitle) {
    if (srcData == null || srcData.toString().trim().isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.camera_alt_rounded, color: Colors.black87),
          const SizedBox(height: 6),
          Text(placeholderTitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(fallbackSubtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      );
    }

    String pathOrData = srcData.toString().trim();

    try {
      // 1. Jika berbentuk URL HTTP/HTTPS
      if (pathOrData.startsWith('http://') || pathOrData.startsWith('https://')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            pathOrData,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => _buildFallbackWidget(placeholderTitle, 'Gagal memuat'),
          ),
        );
      }

      // 2. Jika berbentuk Base64 Image
      if (pathOrData.startsWith('data:image') || pathOrData.length > 200) {
        String cleanBase64 = pathOrData.contains(',') ? pathOrData.split(',').last : pathOrData;
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            base64Decode(cleanBase64),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => _buildFallbackWidget(placeholderTitle, 'Format rusak'),
          ),
        );
      }

      // 3. Jika berbentuk path File Lokal
      File localFile = File(pathOrData);
      if (localFile.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            localFile,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error rendering image: $e");
    }

    return _buildFallbackWidget(placeholderTitle, fallbackSubtitle);
  }

  Widget _buildFallbackWidget(String title, String subtitle) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.broken_image_rounded, color: Colors.black87),
        const SizedBox(height: 6),
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  // Fungsi mengklik tombol Sah & Validasi
  Future<void> _sahDanValidasi() async {
    if (_dataLaporan == null) {
      Navigator.pushNamed(context, '/sukses_selesai');
      return;
    }

    String idLaporan = (_dataLaporan!['idLaporan'] ?? _dataLaporan!['key'] ?? '').toString();

    if (idLaporan.isNotEmpty) {
      try {
        // Update status di Realtime Database Firebase
        await FirebaseDatabase.instance
            .ref()
            .child('laporan')
            .child(idLaporan)
            .update({
          'status': 'Selesai',
          'waktuSelesai': DateTime.now().millisecondsSinceEpoch,
        });
      } catch (e) {
        debugPrint("❌ Gagal mengupdate status ke Firebase: $e");
      }
    }

    if (!mounted) return;
    // Berpindah ke Halaman Sukses Kedua
    Navigator.pushNamed(context, '/sukses_selesai');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF1A3E68)),
        ),
      );
    }

    // Ambil field Foto Awal dari berbagai kemungkinan key
    String fotoAwal = (
        _dataLaporan?['fotoUrl'] ??
            _dataLaporan?['foto'] ??
            _dataLaporan?['fotoAwal'] ??
            _dataLaporan?['gambar'] ??
            ''
    ).toString();

    // Ambil field Foto Perbaikan (Foto Akhir) dari teknisi
    String fotoAkhir = (
        _dataLaporan?['fotoPerbaikan'] ??
            _dataLaporan?['fotoHasil'] ??
            _dataLaporan?['fotoSelesai'] ??
            _dataLaporan?['fotoAkhir'] ??
            _dataLaporan?['buktiPerbaikan'] ??
            ''
    ).toString();

    // Ambil Catatan Lapangan dari teknisi
    String catatanTeknisi = (
        _dataLaporan?['catatanTeknisi'] ??
            _dataLaporan?['catatan'] ??
            _dataLaporan?['catatanLapangan'] ??
            _dataLaporan?['keteranganTeknisi'] ??
            'Tidak ada catatan dari teknisi.'
    ).toString();

    // Subtitle Deskripsi Keluhan Awal
    String deskripsiAwal = (
        _dataLaporan?['kondisiKerusakan'] ??
            _dataLaporan?['deskripsi'] ??
            _dataLaporan?['deskripsiLaporan'] ??
            'Keluhan Pelapor'
    ).toString();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Area Konten Utama Atas
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Tombol Back & Judul Validasi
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
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Validasi',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A3E68),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Label Sub-Judul Validasi
                    const Text(
                      'Validasi Hasil Kerja:',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Row Komparasi Dua Kotak Foto (Awal vs Akhir)
                    Row(
                      children: [
                        // Kotak Bukti Foto Awal Kerusakan
                        Expanded(
                          child: Container(
                            height: 120,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: _buildGambar(fotoAwal, '[Foto Awal]', deskripsiAwal),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Kotak Bukti Foto Akhir Perbaikan Sarpras
                        Expanded(
                          child: Container(
                            height: 120,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4FBF7), // Background hijau tipis
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: _buildGambar(fotoAkhir, '[Foto Akhir]', 'Hasil Perbaikan'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Kotak Catatan dari Petugas Lapangan/Teknisi
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Catatan Lapangan:',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '"$catatanTeknisi"',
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

            // TOMBOL UTAMA BAWAH: SAH & VALIDASI
            Padding(
              padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 24.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2ECC71), // Hijau cerah penanda Sah
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _sahDanValidasi,
                  child: const Text(
                    'Sah & Validasi',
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
}