import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Setup Controller & Key untuk menangani Input Form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final Color themeColor = Colors.blueGrey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- SETUP TAMPILAN (UI) ---
      // Bagian ini mengatur desain (Card, Background, Icon) agar tampilan menarik
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: themeColor,
        title: const Text(
          'REGISTRASI',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Card(
              elevation: 5, 
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15), 
              ),
              child: Padding(
                padding: const EdgeInsets.all(25.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.app_registration,
                      size: 60,
                      color: themeColor,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Buat Akun Baru",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: themeColor,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // --- FORM INPUT DATA ---
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Input Email
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              hintText: 'masukkan email aktif',
                              prefixIcon: Icon(Icons.email, color: themeColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Email tidak boleh kosong';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 20),

                          // Input Nama
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: 'Nama Lengkap',
                              hintText: 'masukkan nama anda',
                              prefixIcon: Icon(Icons.person, color: themeColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Nama tidak boleh kosong';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 20),

                          // Input Password
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              hintText: 'buat password yang aman',
                              prefixIcon: Icon(Icons.lock, color: themeColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Password tidak boleh kosong';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 30),

                          // ---(Tombol Daftar) ---
                          ElevatedButton(
                            onPressed: () async {
                              // 1. Cek validasi form (kosong atau tidak)
                              if (_formKey.currentState!.validate()) {
                                
                                // 2. Tampilkan loading
                                EasyLoading.show();
                                
                                // 3. Persiapan Data & URL API
                                var url = Uri.parse('http://belajar-api.unama.ac.id/api/register');
                                var data = {
                                  'email': _emailController.text,
                                  'name': _nameController.text,
                                  'password': _passwordController.text,
                                };

                                // 4. Kirim ke API (Method POST)
                                var response = await http.post(
                                  url,
                                  body: data,
                                  headers: {'Accept': 'application/json'},
                                );

                                // 5. Matikan loading
                                EasyLoading.dismiss();

                                // 6. Cek Status Code (201 = Berhasil)
                                if (response.statusCode == 201) {
                                  EasyLoading.showSuccess("Hore..Registrasi berhasil");
                                } else {
                                  // Jika Gagal, menampilkan pesan error dari server
                                  var responJson = jsonDecode(response.body);
                                  EasyLoading.showError('Ops...${responJson['message']}');
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeColor, 
                              foregroundColor: Colors.white,
                              fixedSize: const Size(double.maxFinite, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'DAFTAR SEKARANG',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // Navigasi pindah ke Login
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Sudah punya akun?'),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/login');
                                },
                                child: Text(
                                  'Login disini',
                                  style: TextStyle(
                                      color: themeColor,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}