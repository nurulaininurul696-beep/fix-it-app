import 'dart:convert';
import 'package:flutter/foundation.dart'; // Untuk kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_database/firebase_database.dart';

class UpdateLaporanSelesaiPage extends StatefulWidget {
  const UpdateLaporanSelesaiPage({super.key});

  @override
  State<UpdateLaporanSelesaiPage> createState() => _UpdateLaporanSelesaiPageState();
}

class _UpdateLaporanSelesaiPageState extends State<UpdateLaporanSelesaiPage> {
  XFile? _pickedXFile;
  Uint8List? _imageBytes; // Menyimpan data gambar dalam bentuk Byte
  final _picker = ImagePicker();
  final _catatanController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  void _showImageSourceActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF1A3E68)),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF1A3E68)),
                title: const Text('Ambil Foto Baru'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 50,
      );
      if (pickedFile != null) {
        // Membaca file sebagai byte agar kompatibel di Flutter Web & Mobile
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _pickedXFile = pickedFile;
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ Gagal mengambil foto: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _submitLaporanSelesai(Map<dynamic, dynamic> laporan) async {
    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Harap tambahkan Foto Hasil Perbaikan terlebih dahulu!'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() => _isSubmitting = true);

      try {
        String? idLaporan = laporan['idLaporan'] ?? laporan['key'] ?? laporan['id'];

        if (idLaporan != null && idLaporan.isNotEmpty) {
          // Convert Byte Gambar ke Base64
          String base64Image = base64Encode(_imageBytes!);

          DatabaseReference laporanRef =
          FirebaseDatabase.instance.ref().child('laporan').child(idLaporan);

          // Update Status ke 'Validasi'
          await laporanRef.update({
            'status': 'Validasi',
            'fotoSelesai': base64Image,
            'catatanTeknisi': _catatanController.text.trim(),
            'selesaiTimestamp': ServerValue.timestamp,
          });

          if (!mounted) return;

          // Navigasi ke Halaman Success
          Navigator.pushReplacementNamed(context, '/success_perbaikan_selesai');
        } else {
          throw Exception("ID Laporan tidak ditemukan");
        }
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
        if (mounted) setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<dynamic, dynamic> laporan =
    (args is Map<dynamic, dynamic>) ? args : {};

    String namaPelapor = (laporan['namaPelapor'] ?? laporan['pelapor'] ?? 'Aini').toString();
    String lokasi = (laporan['lokasi'] ?? laporan['ruangan'] ?? laporan['lokasiKerusakan'] ?? 'Ruang Sistem Informasi').toString();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Header
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: const Icon(Icons.arrow_back, size: 28, color: Colors.black),
                              ),
                              const SizedBox(width: 16),
                              const Text(
                                'Update Laporan',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A3E68),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // 2. Kotak Unggah Foto (Menggunakan Image.memory untuk Web)
                          GestureDetector(
                            onTap: () => _showImageSourceActionSheet(context),
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(
                                minHeight: 180,
                                maxHeight: 320,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.blue.shade200,
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: _imageBytes != null
                                  ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.memory(
                                  _imageBytes!, // Kompatibel untuk Web & Mobile
                                  fit: BoxFit.contain,
                                ),
                              )
                                  : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.camera_alt, size: 36, color: Colors.grey),
                                  SizedBox(height: 8),
                                  Text(
                                    '[Foto Hasil Perbaikan]',
                                    style: TextStyle(color: Colors.grey, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 3. Kotak Informasi Data Pelapor
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Validasi Data Pelapor: $namaPelapor (Mahasiswa)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Lokasi Perbaikan: $lokasi',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // 4. Input Catatan Lapangan
                          const Text(
                            'Catatan Lapangan:',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _catatanController,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: 'Tuliskan catatan perbaikan di sini...',
                              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                              contentPadding: const EdgeInsets.all(16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFF1A3E68), width: 1.5),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Catatan lapangan wajib diisi oleh teknisi';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),

                      // 5. Tombol Perbaikan Selesai
                      Padding(
                        padding: const EdgeInsets.only(top: 24.0),
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF13AF48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _isSubmitting ? null : () => _submitLaporanSelesai(laporan),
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
                              'PERBAIKAN SELESAI',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}