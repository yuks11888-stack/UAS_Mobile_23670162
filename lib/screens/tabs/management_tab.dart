import 'package:flutter/material.dart';
import '../../helpers/db_helper.dart';
import '../../models/harvest.dart';

class ManagementTab extends StatefulWidget {
  @override
  _ManagementTabState createState() => _ManagementTabState();
}

class _ManagementTabState extends State<ManagementTab> {
  // Variabel State: Mengontrol tampilan mana yang aktif
  // 0 = Menu Utama, 1 = Form Panen, 2 = Form Lahan, 3 = Form Stok
  int _viewIndex = 0; 

  @override
  Widget build(BuildContext context) {
    // Logika Navigasi Sederhana: Cek index lalu tampilkan Form yang sesuai
    if (_viewIndex == 1) return _buildHarvestForm();
    if (_viewIndex == 2) return _buildLandForm();
    if (_viewIndex == 3) return _buildInventoryForm();

    // Tampilan Default: Menu Grid (Pusat Pengelolaan)
    return Scaffold(
      appBar: AppBar(title: Text("Pusat Pengelolaan"), backgroundColor: Colors.green, automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text("Pilih Kategori Kelola", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  _buildMenuCard("Penghasilan Panen", Icons.monetization_on, Colors.green, 1),
                  _buildMenuCard("Kelola Lahan", Icons.map, Colors.brown, 2),
                  _buildMenuCard("Stok & Obat", Icons.inventory, Colors.blue, 3),
                  _buildMenuCard("Lainnya", Icons.settings, Colors.grey, 0),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // Widget Helper untuk membuat tombol kotak (Card)
  Widget _buildMenuCard(String title, IconData icon, Color color, int index) {
    return InkWell(
      onTap: () {
        if (index != 0) setState(() => _viewIndex = index); // Ganti tampilan
        else ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Fitur Lainnya segera hadir!")));
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(radius: 30, backgroundColor: color.withOpacity(0.2), child: Icon(icon, size: 30, color: color)),
            SizedBox(height: 15),
            Text(title, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  // --- FORM 1: INPUT PANEN (CRUD Create Harvest) ---
  Widget _buildHarvestForm() {
    final _cropCtrl = TextEditingController();
    final _weightCtrl = TextEditingController();
    final _dateCtrl = TextEditingController();
    final _costCtrl = TextEditingController();
    final _landCtrl = TextEditingController();
    final _notesCtrl = TextEditingController();
    final _locationCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: Text("Input Panen"), backgroundColor: Colors.green, leading: IconButton(icon: Icon(Icons.arrow_back), onPressed: () => setState(() => _viewIndex = 0))),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            _buildInput(_cropCtrl, "Jenis Tanaman", Icons.grass),
            _buildInput(_weightCtrl, "Total Hasil (Kg/Ton)", Icons.scale),
            _buildInput(_locationCtrl, "Lokasi Lahan (Blok/Desa)", Icons.pin_drop),
            Row(children: [
              Expanded(child: _buildInput(_landCtrl, "Luas Panen (m2)", Icons.aspect_ratio)),
              SizedBox(width: 10),
              Expanded(child: _buildInput(_costCtrl, "Penjualan (Rp)", Icons.monetization_on, isNumber: true)),
            ]),
            TextField(
              controller: _dateCtrl,
              decoration: InputDecoration(labelText: "Tanggal Panen", prefixIcon: Icon(Icons.calendar_today), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
              onTap: () async {
                  // Date Picker Widget
                  DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                  if(picked!=null) _dateCtrl.text = picked.toString().split(' ')[0];
              },
            ),
            SizedBox(height: 10),
            TextField(controller: _notesCtrl, maxLines: 2, decoration: InputDecoration(labelText: "Catatan", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
            SizedBox(height: 20),
            
            // Tombol Simpan ke Database
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: Text("SIMPAN DATA PANEN"),
              onPressed: () async {
                if (_cropCtrl.text.isEmpty) return;
                
                // Membuat Objek Harvest
                final harvest = Harvest(
                  cropName: _cropCtrl.text,
                  weight: _weightCtrl.text,
                  date: _dateCtrl.text.isEmpty ? DateTime.now().toString().split(' ')[0] : _dateCtrl.text,
                  cost: int.tryParse(_costCtrl.text) ?? 0,
                  landArea: _landCtrl.text,
                  notes: _notesCtrl.text,
                  location: _locationCtrl.text,
                );
                
                // Simpan ke SQLite
                await DatabaseHelper.instance.create(harvest);
                
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Panen Tersimpan!")));
                setState(() => _viewIndex = 0); // Kembali ke menu utama
              },
            ))
          ],
        ),
      ),
    );
  }

  // --- FORM 2: INPUT LAHAN (CRUD Create Land) ---
  Widget _buildLandForm() {
    final _nameCtrl = TextEditingController();
    final _areaCtrl = TextEditingController();
    final _cropCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: Text("Registrasi Lahan"), backgroundColor: Colors.brown, leading: IconButton(icon: Icon(Icons.arrow_back), onPressed: () => setState(() => _viewIndex = 0))),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(children: [
          _buildInput(_nameCtrl, "Nama Lahan (Ex: Sawah Blok A)", Icons.map),
          _buildInput(_areaCtrl, "Luas Lahan (m2/Hektar)", Icons.square_foot),
          _buildInput(_cropCtrl, "Tanaman Saat Ini", Icons.grass),
          SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
              child: Text("SIMPAN DATA LAHAN"),
              onPressed: () async {
                // Otomatis set tanggal hari ini
                String today = DateTime.now().toString().split(' ')[0];
                await DatabaseHelper.instance.addLand(_nameCtrl.text, _areaCtrl.text, _cropCtrl.text, today);
                
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lahan Tercatat!")));
                setState(() => _viewIndex = 0);
              },
            ))
        ]),
      ),
    );
  }

  // --- FORM 3: INPUT STOK (CRUD Create Inventory) ---
  Widget _buildInventoryForm() {
    final _nameCtrl = TextEditingController();
    final _typeCtrl = TextEditingController();
    final _qtyCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: Text("Beli Pupuk/Obat"), backgroundColor: Colors.blue, leading: IconButton(icon: Icon(Icons.arrow_back), onPressed: () => setState(() => _viewIndex = 0))),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(children: [
          _buildInput(_nameCtrl, "Nama Barang (Ex: Urea/Bibit Padi)", Icons.shopping_bag),
          _buildInput(_typeCtrl, "Jenis (Pupuk/Obat/Bibit)", Icons.category),
          _buildInput(_qtyCtrl, "Jumlah Dibeli (Sak/Botol)", Icons.numbers),
          SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: Text("SIMPAN INVENTARIS"),
              onPressed: () async {
                String today = DateTime.now().toString().split(' ')[0];
                await DatabaseHelper.instance.addInventory(_nameCtrl.text, _typeCtrl.text, _qtyCtrl.text, today);
                
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Stok Terupdate!")));
                setState(() => _viewIndex = 0);
              },
            ))
        ]),
      ),
    );
  }

  // Widget Helper untuk Input Field agar kode lebih ringkas
  Widget _buildInput(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
      ),
    );
  }
}