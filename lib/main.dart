import 'package:flutter/material.dart';
import 'screens/splash_screen.dart'; // Import halaman awal aplikasi

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Menghilangkan banner 'Debug' di pojok kanan atas
      title: 'PanenTrack 23670162',
      theme: ThemeData(
        primarySwatch: Colors.green, // Mengatur warna tema utama menjadi Hijau
        useMaterial3: false, // Menggunakan gaya Material Design klasik agar tombol lebih tegas
      ),
      // Menentukan halaman pertama yang dibuka saat aplikasi jalan
      home: SplashScreen(), 
    );
  }
}