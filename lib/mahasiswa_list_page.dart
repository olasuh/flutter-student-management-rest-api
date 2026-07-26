import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MahasiswaListPage extends StatefulWidget {
  const MahasiswaListPage({super.key});

  @override
  _MahasiswaListPageState createState() => _MahasiswaListPageState();
}

class _MahasiswaListPageState extends State<MahasiswaListPage> {
  // Fungsi ini dipanggil pertama kali saat halaman dibuka
  @override
  void initState() {
    super.initState();
    getData(); // Langsung ambil data dari API
  }

  List listData = [];

  // --- FUNGSI AMBIL DATA (GET) ---
  void getData() async {
    EasyLoading.show();
    var url = Uri.parse('https://belajar-api.unama.ac.id/api/mahasiswa');
    var respon = await http.get(url);
    var responJson = jsonDecode(respon.body);

    // Update tampilan dengan data baru dari server
    setState(() {
      listData = responJson['data'];
    });
    EasyLoading.dismiss();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueGrey, 
        title: const Text(
          'Data Mahasiswa',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      backgroundColor: Colors.grey[100], 
      
      // --- MENAMPILKAN LIST DATA (LOOPING) ---
      body: ListView.builder(
        padding: const EdgeInsets.all(10), 
        itemCount: listData.length,
        itemBuilder: (BuildContext context, int index) {
          return Card(
            elevation: 3, 
            margin: const EdgeInsets.symmetric(vertical: 6), 
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), 
            ),
            child: ListTile(
              // --- NAVIGASI KE DETAIL ---
              onTap: () {
                Navigator.pushNamed(context, '/mhs-detail',
                    arguments: listData[index]);
              },

              leading: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.blueGrey.shade100,
                backgroundImage: NetworkImage(listData[index]['foto'] ?? ''),
              ),

              title: Text(
                listData[index]['nama'],
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Text(
                "NIM: ${listData[index]['nim']}",
                style: TextStyle(color: Colors.grey[600]),
              ),

              // --- TOMBOL AKSI (EDIT & HAPUS) ---
              trailing: SizedBox(
                width: 96, 
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    //Tombol Edit
                    IconButton(
                      tooltip: "Edit",
                      onPressed: () async {
                        // Pindah ke halaman edit, tunggu sampai selesai, lalu refresh data
                        await Navigator.pushNamed(context, '/mhs-edit',
                            arguments: listData[index]);
                        getData();
                      },
                      icon: const Icon(Icons.edit, color: Colors.indigo),
                    ),
                    
                    // Tombol Hapus 
                    IconButton(
                      tooltip: "Hapus",
                      onPressed: () async {
                        // --- LOGIKA HAPUS DATA (DELETE) ---
                        EasyLoading.show();
                        var url = Uri.parse(
                            'http://belajar-api.unama.ac.id/api/mahasiswa/${listData[index]['id']}');
                        var response = await http.delete(url);

                        if (response.statusCode == 200) {
                          EasyLoading.showSuccess('Data berhasil dihapus');
                          getData(); // Refresh data setelah dihapus
                        } else {
                          var responJson = jsonDecode(response.body);
                          EasyLoading.showError('Ops..' + responJson['message']);
                        }
                        EasyLoading.dismiss();
                        getData();
                      },
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}