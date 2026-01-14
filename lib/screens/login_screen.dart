import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/db_helper.dart';
import 'main_nav_screen.dart';
import 'register_screen.dart'; 

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    // Validasi Input Kosong
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Email dan Password harus diisi!"), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);

    // Cek kecocokan email & password di Database SQLite
    bool isValid = await DatabaseHelper.instance.loginUser(email, password);

    if (isValid) {
      // Ambil nama user untuk ditampilkan di Dashboard
      String name = await DatabaseHelper.instance.getUserName(email);

      // Simpan status login & nama user (Session) menggunakan SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('username', name); 

      setState(() => _isLoading = false);

      // Pindah ke Halaman Utama (Dashboard)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainNavScreen()),
      );
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Email atau Password salah!"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(20),
        width: double.infinity,
        // Desain Background Gradient Hijau
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.green.shade900, Colors.green.shade400])),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.2)),
                  child: Icon(Icons.agriculture, size: 70, color: Colors.white),
                ),
                SizedBox(height: 20),
                Text("PanenTrack", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                SizedBox(height: 40),
                
                // Card Putih untuk Form Login
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 5,
                  child: Padding(
                    padding: const EdgeInsets.all(25.0),
                    child: Column(
                      children: [
                        Text("LOGIN", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green[800])),
                        SizedBox(height: 20),
                        TextField(controller: _emailController, decoration: InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                        SizedBox(height: 15),
                        TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(labelText: "Password", prefixIcon: Icon(Icons.lock), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                        SizedBox(height: 25),
                        
                        // Tombol Masuk
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green[800], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                            child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text("MASUK", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        SizedBox(height: 15),
                        
                        // Navigasi ke Halaman Register jika belum punya akun
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Belum punya akun? "),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterScreen()));
                              },
                              child: Text("Daftar Disini", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}