import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TipsDetailScreen extends StatelessWidget {
  final String title;
  final String content;
  final String imageAsset; 

  const TipsDetailScreen({
    Key? key, 
    required this.title, 
    required this.content,
    this.imageAsset = "assets/placeholder.png"
  }) : super(key: key);

  // Fitur Inovatif: Membagikan konten Tips ke WhatsApp
  Future<void> _shareTips() async {
    final text = "Simak tips bertani ini: *$title*\n\n$content\n\n- Via Aplikasi PanenTrack";
    
    // Membuka aplikasi WhatsApp dengan teks yang sudah disiapkan
    final url = Uri.parse("https://wa.me/?text=${Uri.encodeComponent(text)}");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint("Gagal buka WA");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Tips"),
        backgroundColor: Colors.green,
        actions: [
          // Tombol Share di pojok kanan atas AppBar
          IconButton(
            icon: Icon(Icons.share),
            onPressed: _shareTips,
            tooltip: "Bagikan ke WA",
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Area Gambar (Menggunakan Icon sebagai placeholder)
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.green[100],
              child: Icon(Icons.eco, size: 100, color: Colors.green), 
            ),
            SizedBox(height: 20),
            
            // Judul Tips
            Text(title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green[800])),
            SizedBox(height: 10),
            Divider(),
            SizedBox(height: 10),
            
            // Isi Konten Tips
            Text(
              content,
              style: TextStyle(fontSize: 16, height: 1.5),
              textAlign: TextAlign.justify,
            ),
          ],
        ),
      ),
    );
  }
}