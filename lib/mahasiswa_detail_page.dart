import 'package:flutter/material.dart';

class MahasiswaDetailPage extends StatefulWidget {
  const MahasiswaDetailPage({Key? key}) : super(key: key);

  @override
  _MahasiswaDetailPageState createState() => _MahasiswaDetailPageState();
}

class _MahasiswaDetailPageState extends State<MahasiswaDetailPage> {
  @override
  Widget build(BuildContext context) {
    // --- MENANGKAP DATA (ARGUMENTS) ---
    // Mengambil data Map yang dikirim dari Halaman List saat diklik
    final dataMhs = ModalRoute.of(context)!.settings.arguments as Map;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueGrey,
        iconTheme: const IconThemeData(color: Colors.white),
        // Menampilkan Nama Mahasiswa sebagai Judul
        title: Text(
          dataMhs['nama'],
          style: const TextStyle(color: Colors.white),
        ),
      ),
      // ScrollView biar aman di layar kecil
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- FOTO HEADER ---
            SizedBox(
              width: double.infinity,
              height: 250, 
              child: Image.network(
                dataMhs['foto'] ?? '', // Load url foto
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(child: Icon(Icons.broken_image, size: 50));
                },
              ),
            ),

            // --- DETAIL CARD ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4, 
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Detail Informasi",
                        style: TextStyle(
                          fontSize: 18, 
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey
                        ),
                      ),
                      const Divider(), 
                      const SizedBox(height: 10),

                      // --- MENAMPILKAN DATA (Pakai Fungsi Helper) ---
                      // Kita panggil fungsi _tampilData biar kodingan lebih singkat & rapi
                      _tampilData("NIM", dataMhs['nim']),
                      _tampilData("Nama Lengkap", dataMhs['nama']),
                      _tampilData("Tanggal Lahir", dataMhs['tanggal_lahir']),
                      _tampilData("Program Studi", dataMhs['program_studi']),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- FUNGSI HELPER (WIDGET TAMBAHAN) ---
  // Fungsi ini dibuat supaya kita tidak perlu menulis Text/Padding berulang-ulang di atas.
  Widget _tampilData(String label, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}