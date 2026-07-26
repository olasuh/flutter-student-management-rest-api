import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class MahasiswaEditPage extends StatefulWidget {
  const MahasiswaEditPage({super.key});

  @override
  _MahasiswaEditPageState createState() => _MahasiswaEditPageState();
}

class _MahasiswaEditPageState extends State<MahasiswaEditPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _namacontroller = TextEditingController();
  final TextEditingController _nimcontroller = TextEditingController();
  final TextEditingController _pogramstudicontroller = TextEditingController();
  final TextEditingController _tanggallahircontroller = TextEditingController();

  final Color _themeColor = Colors.blueGrey; 

  // Variabel untuk menampung ID dan status load data
  late int _id;
  bool _isDataLoaded = false;

  // --- FUNGSI DATE PICKER ---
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
    if (picked != null) {
      setState(() {
        _tanggallahircontroller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  // --- UPDATE DATA (PUT) ---
  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      EasyLoading.show();
      
      // Menggunakan ID (_id) di URL untuk update data spesifik
      var url = Uri.parse('http://belajar-api.unama.ac.id/api/mahasiswa/$_id');
      var data = {
        'nama': _namacontroller.text,
        'nim': _nimcontroller.text,
        'tanggal_lahir': _tanggallahircontroller.text,
        'program_studi': _pogramstudicontroller.text,
      };

      // Menggunakan Method PUT untuk ubah data
      var response = await http.put(url, body: data, headers: {
        'Accept': 'application/json',
      });

      EasyLoading.dismiss();

      if (response.statusCode == 200) {
        EasyLoading.showSuccess('Data berhasil diubah');
        Navigator.pop(context); // Kembali ke list
      } else {
        var responJson = jsonDecode(response.body);
        EasyLoading.showError('Ops..' + responJson['message']);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- MENERIMA DATA DARI LIST ---
    // Cek jika data belum dimuat, ambil dari arguments dan isi ke form
    if (_isDataLoaded == false) {
      final dataMhs = ModalRoute.of(context)!.settings.arguments as Map;
      _id = dataMhs['id'];
      _namacontroller.text = dataMhs['nama'];
      _nimcontroller.text = dataMhs['nim'];
      _tanggallahircontroller.text = dataMhs['tanggal_lahir'];
      _pogramstudicontroller.text = dataMhs['program_studi'];
      _isDataLoaded = true;
    }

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
        title: const Text('📝 Ubah Data Mahasiswa', style: TextStyle(fontWeight: FontWeight.bold)),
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
              TextFormField(
                controller: _namacontroller,
                decoration: inputDecoration('Nama Lengkap', Icons.person),
                validator: (value) => (value == null || value.isEmpty) ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20.0),

              TextFormField(
                controller: _nimcontroller,
                keyboardType: TextInputType.number,
                decoration: inputDecoration('Nomor Induk Mahasiswa (NIM)', Icons.credit_card),
                validator: (value) => (value == null || value.isEmpty) ? 'NIM tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20.0),

              TextFormField(
                controller: _tanggallahircontroller,
                decoration: inputDecoration('Tanggal Lahir (YYYY-MM-DD)', Icons.calendar_today).copyWith(
                  suffixIcon: Icon(Icons.arrow_drop_down, color: _themeColor),
                ),
                readOnly: true,
                validator: (value) => (value == null || value.isEmpty) ? 'Tanggal Lahir tidak boleh kosong' : null,
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 20.0),

              DropdownButtonFormField<String>(
                value: _pogramstudicontroller.text.isNotEmpty ? _pogramstudicontroller.text : null,
                decoration: inputDecoration('Program Studi', Icons.school),
                items: const [
                  DropdownMenuItem(value: 'SI', child: Text('Sistem Informasi')),
                  DropdownMenuItem(value: 'TI', child: Text('Teknik Informatika')),
                  DropdownMenuItem(value: 'SKK', child: Text('Sistem Komputer')),
                ],
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _pogramstudicontroller.text = newValue;
                    });
                  }
                },
                validator: (value) => (value == null || value.isEmpty) ? 'Program Studi harus dipilih' : null,
              ),
              const SizedBox(height: 30.0),

              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _submitForm, 
                  icon: const Icon(Icons.save_as), 
                  label: const Text(
                    'Simpan Perubahan',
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