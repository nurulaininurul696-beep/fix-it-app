import 'dart:convert';
import 'package:flutter/material.dart';
// Import halaman Alokasi Teknisi
import 'package:fix_it/views/admin/alokasi_teknisi_page.dart';

class DetailValidasiPage extends StatefulWidget {
  final Map<dynamic, dynamic> laporan;

  const DetailValidasiPage({super.key, required this.laporan});

  @override
  State<DetailValidasiPage> createState() => _DetailValidasiPageState();
}

class _DetailValidasiPageState extends State<DetailValidasiPage> {
  String _selectedPriority = 'HIGH';

  /// Helper untuk menampilkan foto sesuai proporsi asli
  Widget _buildImageWidget(String imageString) {
    if (imageString.isEmpty) {
      return _buildPlaceholder();
    }

    try {
      if (imageString.startsWith('http://') || imageString.startsWith('https://')) {
        return Image.network(
          imageString,
          width: double.infinity,
          fit: BoxFit.fitWidth, // Menyesuaikan tinggi berdasarkan lebar secara proporsional
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      } else {
        String cleanBase64 = imageString;
        if (imageString.contains(',')) {
          cleanBase64 = imageString.split(',').last;
        }

        return Image.memory(
          base64Decode(cleanBase64),
          width: double.infinity,
          fit: BoxFit.fitWidth, // Menyesuaikan tinggi berdasarkan lebar secara proporsional
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      }
    } catch (e) {
      return _buildPlaceholder();
    }
  }

  Widget _buildPlaceholder() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.camera_alt_outlined,
            size: 24,
            color: Colors.black87,
          ),
          SizedBox(height: 8),
          Text(
            '[Foto Lampiran Kerusakan Tidak Tersedia]',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String imageUrl = widget.laporan['fotoUrl'] ?? widget.laporan['foto'] ?? '';
    final String namaFasilitas = widget.laporan['namaFasilitas'] ?? 'Tidak ada data';
    final String kondisi = widget.laporan['kondisiKerusakan'] ?? 'Tidak ada data';
    final String lokasi = widget.laporan['lokasiRuangan'] ?? 'Tidak ada data';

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
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Detail Validasi',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A3E68),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // 1. WADAH LAMPIRAN FOTO (Tinggi bersifat dinamis menyesuaikan foto)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFCBD5E1).withOpacity(0.6),
                          width: 1.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: _buildImageWidget(imageUrl),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // 2. KOTAK INFORMASI DETAIL FASILITAS
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow('Fasilitas:', namaFasilitas),
                          const SizedBox(height: 4),
                          _buildDetailRow('Kondisi:', kondisi),
                          const SizedBox(height: 4),
                          _buildDetailRow('Lokasi:', lokasi),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 3. SELEKSI TINGKAT PRIORITAS
                    const Text(
                      'Set Tingkat Prioritas',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildPriorityCard(
                      value: 'HIGH',
                      label: 'HIGH (Segera Ditangani/Urgent)',
                      dotColor: Colors.red,
                    ),
                    const SizedBox(height: 12),

                    _buildPriorityCard(
                      value: 'LOW',
                      label: 'LOW (Non-Urgent)',
                      dotColor: Colors.amber,
                    ),
                  ],
                ),
              ),
            ),

            // 4. TOMBOL UTAMA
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
                  onPressed: () {
                    // Gabungkan data laporan awal dengan tingkat prioritas yang baru saja dipilih
                    Map<dynamic, dynamic> updatedLaporan = Map.from(widget.laporan);
                    updatedLaporan['prioritas'] = _selectedPriority;

                    // Navigasi ke AlokasiTeknisiPage sambil membawa data laporan
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AlokasiTeknisiPage(laporan: updatedLaporan),
                      ),
                    );
                  },
                  child: const Text(
                    'Alokasikan Teknisi',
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

  Widget _buildDetailRow(String title, String value) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
        children: [
          TextSpan(text: '$title ', style: const TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(text: value),
        ],
      ),
    );
  }

  Widget _buildPriorityCard({
    required String value,
    required String label,
    required Color dotColor,
  }) {
    bool isSelected = _selectedPriority == value;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedPriority = value;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFCBD5E1) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.black87 : const Color(0xFFCBD5E1),
                  width: isSelected ? 5 : 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}