import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'main_nav_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Tunggu 3 detik agar logo terlihat, lalu cek status login
    Timer(Duration(seconds: 3), () => _checkSession());
  }

  // Fungsi pengecekan sesi login menggunakan SharedPreferences
  void _checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    // Ambil data 'isLoggedIn', jika tidak ada anggap false (belum login)
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    // Navigasi halaman:
    // Jika true -> Langsung ke Menu Utama
    // Jika false -> Ke Halaman Login
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => isLoggedIn ? MainNavScreen() : LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.agriculture, size: 100, color: Colors.white),
            SizedBox(height: 20),
            Text("PanenTrack", style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}