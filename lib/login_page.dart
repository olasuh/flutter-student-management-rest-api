import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Key untuk validasi form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  // Controller untuk menangkap input user
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final Color themeColor = Colors.blueGrey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- SETUP TAMPILAN (UI) ---
      // Desain Login menggunakan Card di tengah layar agar fokus dan rapi
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'LOGIN',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: themeColor, 
        elevation: 0,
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
                    // Ikon & Judul Header
                    Icon(
                      Icons.lock_person,
                      size: 60,
                      color: themeColor,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Selamat Datang",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: themeColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Silakan login untuk melanjutkan",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 30),

                    // --- FORM INPUT LOGIN ---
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
                              hintText: 'Masukkan email anda',
                              prefixIcon: Icon(Icons.email, color: themeColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return 'Email tidak boleh kosong';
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
                              hintText: 'Masukkan password anda',
                              prefixIcon: Icon(Icons.vpn_key, color: themeColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return 'Password tidak boleh kosong';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 30),

                          // ---(Tombol Login) ---
                          ElevatedButton(
                            onPressed: () async {
                              // 1. Cek validasi input (kosong atau tidak)
                              if (_formKey.currentState!.validate()) {
                                
                                // 2. Tampilkan Loading
                                EasyLoading.show();
                                
                                // 3. Siapkan URL & Data Login
                                var url = Uri.parse('http://belajar-api.unama.ac.id/api/login');
                                var data = {
                                  'email': _emailController.text,
                                  'password': _passwordController.text,
                                };

                                // 4. Kirim Request ke API (POST)
                                var response = await http.post(
                                  url,
                                  body: data,
                                  headers: {'Accept': 'application/json'},
                                );

                                // 5. Tutup Loading
                                EasyLoading.dismiss();

                                // 6. Cek Hasil (200 = Sukses Login)
                                if (response.statusCode == 200) {
                                  // Jika sukses, pindah ke Home & hapus riwayat login (Replacement)
                                  Navigator.pushReplacementNamed(context, '/home');
                                } else {
                                  // Jika gagal (password salah/email salah), menampilkan error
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
                              'MASUK',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // Navigasi ke Halaman Daftar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Belum punya akun?'),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/register');
                                },
                                child: Text(
                                  'Daftar disini',
                                  style: TextStyle(
                                    color: themeColor,
                                    fontWeight: FontWeight.bold,
                                  ),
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