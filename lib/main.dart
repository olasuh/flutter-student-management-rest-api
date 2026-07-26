import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
// Import halaman-halaman yang akan digunakan dalam aplikasi
import 'mahasiswa_form_page.dart';
import 'mahasiswa_list_page.dart';
import 'mahasiswa_edit_page.dart';
import 'mahasiswa_detail_page.dart';
import 'register_page.dart';
import 'login_page.dart';
import 'home_page.dart';

void main() {
  // Titik awal aplikasi dijalankan
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp sebagai kerangka utama untuk mengatur tema dan navigasi global
    return MaterialApp(
      // Halaman pertama yang muncul saat aplikasi dibuka
      home: RegisterPage(), 
      
      // Inisialisasi EasyLoading agar indikator loading bisa muncul di halaman mana saja
      builder: EasyLoading.init(), 
      
      // Pengaturan tema global (misal: warna AppBar) agar seragam di semua halaman
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blueGrey,
        ),
      ),
      
      // Daftar route (peta navigasi) untuk mempermudah pindah halaman menggunakan nama
      routes: {
        '/mhs-list': (context) => MahasiswaListPage(),
        '/mhs-form': (context) => MahasiswaFormPage(),
        '/mhs-edit': (context) => MahasiswaEditPage(),
        '/mhs-detail': (context) => MahasiswaDetailPage(),
        '/register': (context) => RegisterPage(),
        '/login': (context) => LoginPage(),
        '/home': (context) => HomePage(),
      },
    );
  }
}