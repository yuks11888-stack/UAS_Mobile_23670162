import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart'; 
import '../login_screen.dart';

class ProfileTab extends StatefulWidget {
  @override
  _ProfileTabState createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  String userName = "Petani";
  String? _imagePath; // Variabel State untuk path foto

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Mengambil data user dan foto dari SharedPreferences
  void _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('username') ?? "Petani";
      _imagePath = prefs.getString('profile_image');
    });
  }

  // Fitur: Mengambil gambar dari Galeri
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image', image.path); // Simpan path permanen
      setState(() {
        _imagePath = image.path;
      });
    }
  }

  // Proses Logout: Hapus sesi dan kembali ke Login
  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Desain Header Profil (Hijau Melengkung)
            Container(
              padding: EdgeInsets.only(top: 60, bottom: 30),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
              ),
              child: Column(
                children: [
                  // Widget Stack untuk menumpuk Foto dan Ikon Edit
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white,
                        // Tampilkan file foto jika ada, jika tidak pakai icon default
                        backgroundImage: _imagePath != null 
                            ? FileImage(File(_imagePath!)) 
                            : null,
                        child: _imagePath == null 
                            ? Icon(Icons.person, size: 60, color: Colors.green) 
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: InkWell(
                          onTap: _pickImage, // Trigger ambil foto
                          child: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.green)),
                            child: Icon(Icons.camera_alt, color: Colors.green, size: 20),
                          ),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 15),
                  Text(userName, style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  Text("Petani Profesional", style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            
            SizedBox(height: 20),

            // Menu Pilihan (Dummy UI)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Column(
                  children: [
                    ListTile(leading: Icon(Icons.group, color: Colors.blue), title: Text("Forum Petani"), trailing: Icon(Icons.arrow_forward_ios, size: 14)),
                    Divider(height: 1),
                    ListTile(leading: Icon(Icons.thumb_up, color: Colors.orange), title: Text("Rating Panen"), trailing: Icon(Icons.arrow_forward_ios, size: 14)),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),
            
            // Menu Pengaturan & Logout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Column(
                  children: [
                    ListTile(leading: Icon(Icons.notifications), title: Text("Notifikasi"), trailing: Switch(value: true, onChanged: (v){}, activeColor: Colors.green)),
                    Divider(height: 1),
                    ListTile(leading: Icon(Icons.language), title: Text("Bahasa"), trailing: Text("Indonesia", style: TextStyle(color: Colors.grey))),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.logout, color: Colors.red),
                      title: Text("Keluar Akun", style: TextStyle(color: Colors.red)),
                      onTap: _logout, // Panggil fungsi logout
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}