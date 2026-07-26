import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class MahasiswaFormPage extends StatefulWidget {
  const MahasiswaFormPage({super.key});

  @override
  _MahasisawaFormPageState createState() => _MahasisawaFormPageState();
}

class _MahasisawaFormPageState extends State<MahasiswaFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  // --- CONTROLLER INPUT ---
  // Variabel ini untuk menampung data yang diketik user
  final TextEditingController _namacontroller = TextEditingController();
  final TextEditingController _nimcontroller = TextEditingController();
  final TextEditingController _pogramstudicontroller = TextEditingController(
    text: 'SI', // Default value
  );
  final TextEditingController _tanggallahircontroller = TextEditingController();

  final Color _themeColor = Colors.blueGrey;

  // --- FUNGSI DATE PICKER ---
  // Logika untuk memunculkan kalender saat input tanggal diklik
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: _themeColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    // Jika user memilih tanggal, format jadi tahun-bulan-hari
    if (picked != null) {
      setState(() {
        _tanggallahircontroller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  // ---(SUBMIT DATA) ---
  Future<void> _submitForm() async {
    // 1. Cek Validasi Form (Kosong atau tidak)
    if (_formKey.currentState!.validate()) {
      EasyLoading.show();
      
      // 2. Siapkan URL & Data Mahasiswa
      var url = Uri.parse('http://belajar-api.unama.ac.id/api/mahasiswa');
      var data = {
        'nama': _namacontroller.text,
        'nim': _nimcontroller.text,
        'tanggal_lahir': _tanggallahircontroller.text,
        'program_studi': _pogramstudicontroller.text,
      };

      // 3. Kirim Request POST ke API
      var response = await http.post(url, body: data, headers: {
        'Accept': 'application/json',
      });

      EasyLoading.dismiss();

      // 4. Cek Status (201 = Sukses Disimpan)
      if (response.statusCode == 201) {
        EasyLoading.showSuccess('Data berhasil disimpan');
        Navigator.pop(context); // Kembali ke halaman list
      } else {
        var responJson = jsonDecode(response.body);
        EasyLoading.showError('Ops..' + responJson['message']);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inputDecoration = (String label, IconData icon) => InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: _themeColor),
          prefixIcon: Icon(icon, color: _themeColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: _themeColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: _themeColor, width: 2.0),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('📝 Tambah Data Mahasiswa', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: _themeColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- INPUT NAMA ---
              TextFormField(
                controller: _namacontroller,
                decoration: inputDecoration('Nama Lengkap', Icons.person),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20.0),

              // --- INPUT NIM ---
              TextFormField(
                controller: _nimcontroller,
                keyboardType: TextInputType.number,
                decoration: inputDecoration('Nomor Induk Mahasiswa (NIM)', Icons.credit_card),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'NIM tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20.0),

              // --- INPUT TANGGAL LAHIR ---
              TextFormField(
                controller: _tanggallahircontroller,
                decoration: inputDecoration('Tanggal Lahir (YYYY-MM-DD)', Icons.calendar_today).copyWith(
                  suffixIcon: Icon(Icons.arrow_drop_down, color: _themeColor),
                ),
                readOnly: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tanggal Lahir tidak boleh kosong';
                  }
                  return null;
                },
                onTap: () => _selectDate(context), // Panggil fungsi Date Picker
              ),
              const SizedBox(height: 20.0),

              // --- DROPDOWN PRODI ---
              DropdownButtonFormField<String>(
                value: _pogramstudicontroller.text,
                decoration: inputDecoration('Program Studi', Icons.school),
                items: const [
                  DropdownMenuItem(value: 'SI', child: Text('Sistem Informasi')),
                  DropdownMenuItem(value: 'TI', child: Text('Teknik Informatika')),
                  DropdownMenuItem(value: 'SK', child: Text('Sistem Komputer')),
                ],
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _pogramstudicontroller.text = newValue;
                    });
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Program Studi harus dipilih';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30.0),

              // --- TOMBOL SIMPAN ---
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _submitForm, // Panggil logika submit
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Simpan Data',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _themeColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                ),
              ),
              const SizedBox(height: 20.0),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _namacontroller.dispose();
    _nimcontroller.dispose();
    _pogramstudicontroller.dispose();
    _tanggallahircontroller.dispose();
    super.dispose();
  }
}