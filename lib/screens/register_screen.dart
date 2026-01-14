import 'package:flutter/material.dart';
import '../helpers/db_helper.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controller untuk menangkap input teks
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _register() async {
    // Validasi: Pastikan semua kolom terisi
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Semua kolom harus diisi!"), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);

    // Proses Simpan User Baru ke SQLite
    await DatabaseHelper.instance.registerUser(
      _nameController.text,
      _emailController.text,
      _passwordController.text
    );

    setState(() => _isLoading = false);

    // Tampilkan pesan sukses dan kembali ke halaman Login
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Pendaftaran Berhasil! Silakan Login."), backgroundColor: Colors.green));
    Navigator.pop(context); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Daftar Akun Baru"), backgroundColor: Colors.green),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(Icons.person_add, size: 80, color: Colors.green),
            SizedBox(height: 20),
            
            // Form Input
            TextField(controller: _nameController, decoration: InputDecoration(labelText: "Nama Lengkap", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
            SizedBox(height: 15),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: "Email", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
            SizedBox(height: 15),
            TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(labelText: "Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
            SizedBox(height: 30),
            
            // Tombol Daftar
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _register,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text("DAFTAR SEKARANG", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}