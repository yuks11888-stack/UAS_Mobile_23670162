import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; 
import '../helpers/db_helper.dart';
import '../models/harvest.dart';

class EditScreen extends StatefulWidget {
  // Menerima objek data dari halaman sebelumnya (Passing Data)
  final Harvest harvest; 

  const EditScreen({Key? key, required this.harvest}) : super(key: key);

  @override
  _EditScreenState createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  // Controller untuk menangani input teks
  final _cropCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _landCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(); 

  @override
  void initState() {
    super.initState();
    // Mengisi form dengan data lama saat layar dibuka (Pre-fill)
    _cropCtrl.text = widget.harvest.cropName;
    _weightCtrl.text = widget.harvest.weight;
    _dateCtrl.text = widget.harvest.date;
    _costCtrl.text = widget.harvest.cost.toString();
    _landCtrl.text = widget.harvest.landArea;
    _notesCtrl.text = widget.harvest.notes;
    _locationCtrl.text = widget.harvest.location; 
  }

  Future<void> _updateData() async {
    // Membuat objek baru dengan data yang sudah diedit
    final updatedHarvest = Harvest(
      id: widget.harvest.id, // ID harus tetap sama agar tidak jadi data baru
      cropName: _cropCtrl.text,
      weight: _weightCtrl.text,
      date: _dateCtrl.text,
      cost: int.tryParse(_costCtrl.text) ?? 0,
      landArea: _landCtrl.text,
      notes: _notesCtrl.text,
      location: _locationCtrl.text, 
    );

    // Memanggil fungsi update di DatabaseHelper
    await DatabaseHelper.instance.update(updatedHarvest); 
    
    Navigator.pop(context, true); // Kembali ke layar sebelumnya
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Data Berhasil Diupdate!")));
  }

  // Fitur Inovatif: Mengirim laporan via WhatsApp menggunakan 'url_launcher'
  Future<void> _shareWA() async {
    final text = "Laporan Panen: ${widget.harvest.cropName}\nLokasi: ${widget.harvest.location}\nBerat: ${widget.harvest.weight}\nTanggal: ${widget.harvest.date}\nCatatan: ${widget.harvest.notes}";
    
    // Format URL Scheme WhatsApp
    final url = Uri.parse("https://wa.me/?text=${Uri.encodeComponent(text)}");
    
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal buka WhatsApp")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Data Panen"),
        backgroundColor: Colors.green,
        actions: [
          // Tombol Share di pojok kanan atas
          IconButton(
            icon: Icon(Icons.share),
            tooltip: "Kirim ke WA",
            onPressed: _shareWA, 
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            _buildInput(_cropCtrl, "Jenis Tanaman", Icons.grass),
            _buildInput(_weightCtrl, "Total Hasil", Icons.scale),
            _buildInput(_costCtrl, "Hasil Penjualan (Rp)", Icons.monetization_on, isNumber: true),
            _buildInput(_locationCtrl, "Lokasi Lahan", Icons.pin_drop),
            _buildInput(_landCtrl, "Luas Lahan", Icons.map),
            
            // Input Tanggal dengan DatePicker
            TextField(
              controller: _dateCtrl,
              decoration: InputDecoration(labelText: "Tanggal", border: OutlineInputBorder(), prefixIcon: Icon(Icons.calendar_today)),
              onTap: () async {
                  DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                  if(picked!=null) _dateCtrl.text = picked.toString().split(' ')[0];
              },
            ),
            SizedBox(height: 10),
            TextField(controller: _notesCtrl, maxLines: 3, decoration: InputDecoration(labelText: "Catatan", border: OutlineInputBorder())),
            SizedBox(height: 20),
            
            // Tombol Simpan
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _updateData,
                child: Text("SIMPAN PERUBAHAN"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            )
          ],
        ),
      ),
    );
  }

  // Widget Helper untuk Text Field
  Widget _buildInput(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder(), prefixIcon: Icon(icon)),
      ),
    );
  }
}