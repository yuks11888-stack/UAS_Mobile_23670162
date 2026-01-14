import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../../helpers/db_helper.dart';
import '../../models/harvest.dart';
import '../edit_screen.dart';

class HistoryTab extends StatefulWidget {
  @override
  _HistoryTabState createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  // List untuk menampung gabungan data (Panen, Lahan, Stok)
  List<Map<String, dynamic>> mixedHistory = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  // Fungsi: Mengambil dan menggabungkan data dari 3 tabel database
  void _refreshList() async {
    setState(() => isLoading = true);

    final harvests = await DatabaseHelper.instance.readAllHarvests();
    final lands = await DatabaseHelper.instance.readAllLands();
    final inventory = await DatabaseHelper.instance.readAllInventory();
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    List<Map<String, dynamic>> temp = [];

    // 1. Masukkan data Panen ke list sementara
    for (var h in harvests) {
      temp.add({
        'id': h.id,
        'type': 'harvest', // Penanda tipe untuk logika hapus/edit
        'date': h.date,
        'title': "Panen: ${h.cropName}",
        'subtitle': "Berat: ${h.weight} | Lokasi: ${h.location}\nLuas: ${h.landArea} | Jual: ${currency.format(h.cost)}",
        'icon': Icons.grass,
        'color': Colors.green,
        'originalData': h 
      });
    }

    // 2. Masukkan data Lahan ke list sementara
    for (var l in lands) {
      temp.add({
        'id': l['id'],
        'type': 'land',
        'date': l['date'],
        'title': "Registrasi Lahan: ${l['name']}",
        'subtitle': "Luas: ${l['area']} | Tanaman: ${l['current_crop']}",
        'icon': Icons.map,
        'color': Colors.brown,
      });
    }

    // 3. Masukkan data Inventaris ke list sementara
    for (var i in inventory) {
      temp.add({
        'id': i['id'],
        'type': 'inventory',
        'date': i['date'],
        'title': "Beli Stok: ${i['name']}",
        'subtitle': "Jml: ${i['quantity']} | Tipe: ${i['type']}",
        'icon': Icons.shopping_bag,
        'color': Colors.blue,
      });
    }

    // Urutkan semua data berdasarkan tanggal (Terbaru di atas)
    temp.sort((a, b) => b['date'].compareTo(a['date']));

    setState(() {
      mixedHistory = temp;
      isLoading = false;
    });
  }

  // Fungsi Hapus: Mengecek tipe data dulu baru menghapus dari tabel yang sesuai
  void _deleteItem(int id, String type) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Hapus Data?"),
        content: Text("Data ini akan dihapus permanen."),
        actions: [
          TextButton(onPressed: ()=>Navigator.pop(ctx), child: Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Hapus"),
            onPressed: () async {
              // Logika percabangan penghapusan
              if (type == 'harvest') await DatabaseHelper.instance.delete(id);
              if (type == 'land') await DatabaseHelper.instance.deleteLand(id);
              if (type == 'inventory') await DatabaseHelper.instance.deleteInventory(id);
              
              Navigator.pop(ctx);
              _refreshList(); // Refresh list setelah hapus
            },
          )
        ],
      )
    );
  }

  // Fitur Inovatif: Export Laporan ke PDF menggunakan library 'printing'
  void _exportPDF() async {
    final data = await DatabaseHelper.instance.readAllHarvests();
    if (data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Tidak ada data panen")));
      return;
    }
    
    final doc = pw.Document();
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    // Desain halaman PDF
    doc.addPage(pw.Page(build: (pw.Context context) {
      return pw.Column(children: [
        pw.Header(level: 0, child: pw.Text("Laporan Hasil Panen", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold))),
        pw.SizedBox(height: 20),
        // Membuat tabel di dalam PDF
        pw.Table.fromTextArray(
          context: context, border: pw.TableBorder.all(), headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
          data: <List<String>>[
            <String>['Tanaman', 'Lokasi', 'Berat', 'Tanggal', 'Penjualan'],
            ...data.map((item) => [item.cropName, item.location, item.weight, item.date, currency.format(item.cost)])
          ],
        ),
      ]);
    }));
    
    // Membuka preview print/share
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => doc.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Riwayat Aktivitas"),
        backgroundColor: Colors.green,
        automaticallyImplyLeading: false,
        actions: [
          // Tombol Export PDF di pojok kanan atas
          IconButton(icon: Icon(Icons.picture_as_pdf), tooltip: "Export PDF", onPressed: _exportPDF)
        ],
      ),
      // Cek loading -> Cek data kosong -> Tampilkan List
      body: isLoading ? Center(child: CircularProgressIndicator()) : 
      mixedHistory.isEmpty ? Center(child: Text("Belum ada aktivitas.")) :
      ListView.builder(
        padding: EdgeInsets.all(10),
        itemCount: mixedHistory.length,
        itemBuilder: (context, index) {
          final item = mixedHistory[index];
          
          return Card(
            elevation: 3,
            margin: EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: ListTile(
                // Ikon berbeda tiap tipe (Panen/Lahan/Stok)
                leading: CircleAvatar(
                  backgroundColor: (item['color'] as Color).withOpacity(0.1),
                  child: Icon(item['icon'], color: item['color']),
                ),
                title: Text(item['title'], style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 5),
                    Text(item['subtitle'], style: TextStyle(color: Colors.black87)), 
                    SizedBox(height: 5),
                    Text(item['date'], style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tombol Edit (Hanya muncul jika tipe = harvest)
                    if (item['type'] == 'harvest')
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () async {
                          // Mengirim data object ke layar Edit (Passing Data)
                          await Navigator.push(context, MaterialPageRoute(builder: (context) => EditScreen(harvest: item['originalData'])));
                          _refreshList();
                        },
                      ),
                    // Tombol Hapus (Muncul untuk semua tipe)
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteItem(item['id'], item['type']),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}