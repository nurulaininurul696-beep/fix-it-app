import 'dart:convert'; // Untuk mengonversi gambar ke Base64
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class BuatLaporanPage extends StatefulWidget {
  const BuatLaporanPage({super.key});

  @override
  State<BuatLaporanPage> createState() => _BuatLaporanPageState();
}

class _BuatLaporanPageState extends State<BuatLaporanPage> {
  final _fasilitasController = TextEditingController();
  final _kondisiController = TextEditingController();
  final _lokasiController = TextEditingController();

  Uint8List? _selectedImageBytes;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  String _namaMahasiswa = "Mahasiswa";

  @override
  void initState() {
    super.initState();
    _fetchNamaMahasiswa();
  }

  void _fetchNamaMahasiswa() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference userRef =
        FirebaseDatabase.instance.ref().child('users').child(user.uid);
        DataSnapshot snapshot = await userRef.get();
        if (snapshot.exists) {
          Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
          setState(() {
            _namaMahasiswa = (data['nama'] ?? data['name'] ?? "Mahasiswa").toString();
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching name: $e");
    }
  }

  @override
  void dispose() {
    _fasilitasController.dispose();
    _kondisiController.dispose();
    _lokasiController.dispose();
    super.dispose();
  }

  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF1A3E68)),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF1A3E68)),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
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
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 500,   // Kompres gambar agar muat di Realtime Database
        maxHeight: 500,
        imageQuality: 40,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint('Gagal mengambil gambar: $e');
    }
  }

  void _handleSubmitReport() async {
    String fasilitas = _fasilitasController.text.trim();
    String kondisi = _kondisiController.text.trim();
    String lokasi = _lokasiController.text.trim();

    if (fasilitas.isEmpty || kondisi.isEmpty || lokasi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Semua kolom input wajib diisi!'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_selectedImageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Silakan lampirkan foto bukti kerusakan!'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      User? user = FirebaseAuth.instance.currentUser;
      String uid = user?.uid ?? "mhs_guest";

      // CONVERT GAMBAR KE BASE64 (TIDAK PERLU FIREBASE STORAGE)
      String base64Image = base64Encode(_selectedImageBytes!);
      String imageString = "data:image/jpeg;base64,$base64Image";

      // SIMPAN LANGSUNG KE REALTIME DATABASE
      DatabaseReference laporanRef = FirebaseDatabase.instance.ref().child('laporan');
      String? newLaporanKey = laporanRef.push().key;

      if (newLaporanKey != null) {
        Map<String, dynamic> dataLaporan = {
          'idLaporan': newLaporanKey,
          'idMahasiswa': uid,
          'namaPelapor': _namaMahasiswa,
          'namaFasilitas': fasilitas,
          'kondisiKerusakan': kondisi,
          'lokasiRuangan': lokasi,
          'fotoUrl': imageString, // Gambar disimpan dalam format string Base64
          'status': 'Menunggu',
          'urgensi': '-',
          'idTeknisi': '-',
          'timestamp': ServerValue.timestamp,
        };

        await laporanRef.child(newLaporanKey).set(dataLaporan);

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/sukses_laporan');
        }
      }
    } catch (e) {
      debugPrint("❌ Gagal mengirim laporan: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal mengirim: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back, size: 28, color: Colors.black87),
                              onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard_mhs'),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Form Laporan Kerusakan',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF003366),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        const Text('Nama Fasilitas', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _fasilitasController,
                          decoration: InputDecoration(
                            hintText: 'AC / Kursi / Proyektor',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE2D5D5), width: 1.5)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF5BA4BF), width: 1.5)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text('Ciri-ciri / Kondisi Kerusakan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _kondisiController,
                          decoration: InputDecoration(
                            hintText: 'AC Mati total dan air menetes bocor',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE2D5D5), width: 1.5)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF5BA4BF), width: 1.5)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text('Lokasi Ruangan / Kelas', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _lokasiController,
                          decoration: InputDecoration(
                            hintText: 'Ruang 1 Sistem Informasi',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE2D5D5), width: 1.5)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF5BA4BF), width: 1.5)),
                          ),
                        ),
                        const SizedBox(height: 28),
                        GestureDetector(
                          onTap: _showImageSourceOptions,
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7FCFC),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade400, width: 1),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: _selectedImageBytes == null
                                ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt_outlined, size: 28, color: Colors.black87),
                                  SizedBox(height: 12),
                                  Text('[Foto Lampiran Kerusakan]', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
                                ],
                              ),
                            )
                                : ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(_selectedImageBytes!, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF5BA4BF),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            onPressed: _isUploading ? null : _handleSubmitReport,
                            child: _isUploading
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text('Kirim Laporan Ke Sistem', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}