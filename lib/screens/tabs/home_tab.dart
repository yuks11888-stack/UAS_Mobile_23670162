import 'dart:io';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart'; 
import '../../helpers/db_helper.dart';
import '../tips_detail_screen.dart';

class HomeTab extends StatefulWidget {
  @override
  _HomeTabState createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String userName = "Petani";
  String totalWeightDisplay = "0 Kg";
  String totalCostDisplay = "Rp 0";
  String topProfitCrop = "-";
  String topFreqCrop = "-";

  // Variabel dropdown Analisa
  String? selectedPlant;
  String? selectedFertilizer;
  String predictionResult = "";

  // Variabel Galeri
  List<String> galleryPaths = [];

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadRealTimeStats();
    _loadGallery();
  }

  // Ambil nama user dari session Login
  void _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('username') ?? "Petani";
    });
  }

  // FITUR INOVATIF: Galeri Dokumentasi
  // 1. Load path gambar dari penyimpanan lokal
  void _loadGallery() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      galleryPaths = prefs.getStringList('harvest_gallery') ?? [];
    });
  }

  // 2. Fungsi Ambil Foto dari Galeri HP
  Future<void> _addPhoto() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      final prefs = await SharedPreferences.getInstance();
      galleryPaths.add(image.path); // Simpan path ke List
      await prefs.setStringList('harvest_gallery', galleryPaths); // Simpan permanen
      setState(() {}); 
    }
  }

  // Hitung Statistik Dashboard secara Realtime
  void _loadRealTimeStats() async {
    final stats = await DatabaseHelper.instance.calculateStats();
    final topStats = await DatabaseHelper.instance.getTopStats();
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    
    setState(() {
      // Format Konversi Kg -> Ton jika > 1000
      double weight = stats['totalWeight'];
      if (weight >= 1000) {
        totalWeightDisplay = "${(weight / 1000).toStringAsFixed(1)} Ton";
      } else {
        totalWeightDisplay = "${weight.toStringAsFixed(0)} Kg";
      }
      totalCostDisplay = currency.format(stats['totalCost']);
      topProfitCrop = topStats['topProfit']!;
      topFreqCrop = topStats['topFreq']!;
    });
  }

  // Logika Cerdas Sederhana (Rule-Based System)
  void _predictSuitability() {
    if (selectedPlant == null || selectedFertilizer == null) {
      setState(() => predictionResult = "Pilih tanaman & pupuk dulu!");
      return;
    }
    String res = "Kurang Cocok";
    Color color = Colors.orange;

    // Aturan Pengetahuan Pertanian
    if (selectedPlant == "Padi" && selectedFertilizer == "Urea") {
      res = "SANGAT COCOK! Urea mempercepat daun padi.";
      color = Colors.green;
    } else if (selectedPlant == "Jagung" && selectedFertilizer == "NPK") {
      res = "COCOK. NPK bagus untuk tongkol jagung.";
      color = Colors.green;
    } else if (selectedPlant == "Cabai" && selectedFertilizer == "ZA") {
      res = "COCOK. ZA menambah rasa pedas.";
      color = Colors.green;
    } else if (selectedPlant == "Padi" && selectedFertilizer == "Kapur Dolomit") {
      res = "Hati-hati. Kapur hanya untuk tanah asam.";
      color = Colors.red;
    }
    
    // Tampilkan hasil via Dialog
    showDialog(
      context: context, 
      builder: (ctx) => AlertDialog(
        title: Text("Hasil Analisa"),
        content: Text(res, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        actions: [TextButton(onPressed: ()=>Navigator.pop(ctx), child: Text("OK"))],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header dengan Gradient Hijau
            Container(
              padding: EdgeInsets.fromLTRB(20, 60, 20, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.green.shade800, Colors.green.shade500]),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Halo, $userName 👋", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                          Text("Semangat bertani hari ini!", style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                      // Widget Cuaca Dummy
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
                        child: Row(children: [Icon(Icons.wb_sunny, color: Colors.yellow, size: 20), SizedBox(width: 5), Text("32°C", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
                      )
                    ],
                  ),
                  SizedBox(height: 25),
                  // Kartu Statistik Utama
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatCard("Total Panen", totalWeightDisplay, Icons.grass),
                      _buildStatCard("Total Omzet", totalCostDisplay, Icons.monetization_on),
                    ],
                  )
                ],
              ),
            ),
            
            SizedBox(height: 20),
            
            // 2. Info Carousel (Slider Berita/Info)
            CarouselSlider(
              options: CarouselOptions(height: 150, autoPlay: true, viewportFraction: 0.9),
              items: [
                _buildInfoCard("Musim Hujan", "Cocok tanam Padi Ciherang agar hasil maksimal.", Colors.blue.shade100),
                _buildInfoCard("Harga Pasar", "Jagung sedang naik Rp 5.000/kg, saat tepat jual.", Colors.orange.shade100),
                _buildInfoCard("Waspada Hama", "Wereng coklat aktif di sore hari, cek daun padi.", Colors.red.shade100), 
              ].map((i) => Builder(builder: (BuildContext context) => i)).toList(),
            ),

            // 3. FITUR GALERI FOTO (Menampilkan Foto Dokumentasi)
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 10), child: Text("Galeri Panen", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            Container(
              height: 100,
              padding: EdgeInsets.only(left: 20),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  // Tombol Tambah Foto
                  InkWell(
                    onTap: _addPhoto,
                    child: Container(
                      width: 100,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo, color: Colors.green), Text("Upload", style: TextStyle(fontSize: 10))]),
                    ),
                  ),
                  SizedBox(width: 10),
                  // Menampilkan List Foto yang sudah di-upload
                  ...galleryPaths.map((path) => Container(
                    width: 100,
                    margin: EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(image: FileImage(File(path)), fit: BoxFit.cover),
                    ),
                  ))
                ],
              ),
            ),

            // 4. Fitur Prediksi Pupuk (Dropdown Analisa)
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 10), child: Text("Cek Kecocokan Pupuk", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButton<String>(
                          isExpanded: true, hint: Text("Pilih Tanaman"), value: selectedPlant,
                          items: ["Padi", "Jagung", "Cabai", "Bawang"].map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                          onChanged: (val) => setState(() => selectedPlant = val),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: DropdownButton<String>(
                          isExpanded: true, hint: Text("Pilih Pupuk"), value: selectedFertilizer,
                          items: ["Urea", "NPK", "ZA", "Kapur Dolomit"].map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                          onChanged: (val) => setState(() => selectedFertilizer = val),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _predictSuitability,
                    icon: Icon(Icons.analytics),
                    label: Text("ANALISA KECOCOKAN"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                  )
                ],
              ),
            ),

            // 5. Kartu Statistik Performa (Paling Cuan & Sering Ditanam)
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 10), child: Text("Statistik Performa", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(child: _buildPerformanceCard("Sering Ditanam", topFreqCrop, Colors.blue[50]!, Colors.blue)),
                  SizedBox(width: 10),
                  Expanded(child: _buildPerformanceCard("Paling Cuan", topProfitCrop, Colors.orange[50]!, Colors.orange)),
                ],
              ),
            ),
            
            // 6. List Tips Bertani (Navigasi ke Detail)
            SizedBox(height: 20),
            Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text("Tips Bertani", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            ListView(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildTipItem(context, "Atasi Daun Kuning", "Masalah daun kuning sering karena kurang Nitrogen. Gunakan Urea pas di pagi hari."),
                _buildTipItem(context, "Irigasi Hemat Air", "Gunakan sistem tetes (drip) untuk menghemat air hingga 40%."),
              ],
            ),

            // 7. Seksi Berita
            SizedBox(height: 20),
            Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text("Berita Pertanian", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            _buildNewsSection(),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- Widget Helper (Memecah UI agar kode lebih bersih) ---
  
  Widget _buildPerformanceCard(String title, String val, Color bgColor, Color textColor) {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: textColor.withOpacity(0.3))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          SizedBox(height: 5),
          Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String val, IconData icon) {
    return Container(
      width: 150,
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
      child: Column(children: [Icon(icon, color: Colors.green), SizedBox(height: 5), Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold), textAlign: TextAlign.center,), Text(title, style: TextStyle(color: Colors.grey, fontSize: 12))]),
    );
  }

  Widget _buildInfoCard(String title, String content, Color color) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 5),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text(content)]),
    );
  }

  Widget _buildTipItem(BuildContext context, String title, String fullContent) {
    return Card(
      margin: EdgeInsets.only(bottom: 10),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          // Navigasi ke Halaman Detail Tips
          Navigator.push(context, MaterialPageRoute(builder: (context) => TipsDetailScreen(title: title, content: fullContent)));
        },
        child: ListTile(
          leading: Container(padding: EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle), child: Icon(Icons.lightbulb, color: Colors.amber)),
          title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text("Baca selengkapnya...", style: TextStyle(fontSize: 12)),
          trailing: Icon(Icons.arrow_forward_ios, size: 14),
        ),
      ),
    );
  }

  Widget _buildNewsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _newsItem("Subsidi Pupuk", "Pemerintah resmi tambah kuota subsidi...", "12 Jan"),
          Divider(),
          _newsItem("Teknologi Baru", "Mesin combine harvester makin efisien...", "10 Jan"),
        ],
      ),
    );
  }

  Widget _newsItem(String title, String snippet, String date) {
    return Row(
      children: [
        Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)), child: Icon(Icons.newspaper, color: Colors.grey)),
        SizedBox(width: 15),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), SizedBox(height: 4), Text(snippet, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600], fontSize: 12))])),
        Text(date, style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10)),
      ],
    );
  }
}