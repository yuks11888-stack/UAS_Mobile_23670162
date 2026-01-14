import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/harvest.dart';

class DatabaseHelper {
  // Pola Singleton agar hanya ada satu koneksi database
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Getter database: cek jika sudah ada, jika belum buat baru
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('panen_v6.db'); 
    return _database!;
  }

  // Membuka path database di penyimpanan lokal
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Membuat struktur tabel saat aplikasi pertama kali dijalankan
  Future _createDB(Database db, int version) async {
    // 1. Tabel Utama: Menyimpan data hasil panen
    await db.execute('''
    CREATE TABLE harvests (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      crop_name TEXT NOT NULL,
      weight TEXT NOT NULL,
      date TEXT NOT NULL,
      cost INTEGER NOT NULL,
      land_area TEXT NOT NULL,
      notes TEXT NOT NULL,
      location TEXT NOT NULL
    )
    ''');

    // 2. Tabel User: Untuk fitur Login & Register
    await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT NOT NULL,
      password TEXT NOT NULL
    )
    ''');

    // 3. Tabel Lahan: Data lahan garapan
    await db.execute('''
    CREATE TABLE lands (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      area TEXT NOT NULL,
      current_crop TEXT, 
      status TEXT NOT NULL,
      date TEXT NOT NULL
    )
    ''');

    // 4. Tabel Inventaris: Data stok pupuk/alat
    await db.execute('''
    CREATE TABLE inventory (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL, 
      quantity TEXT NOT NULL,
      notes TEXT,
      date TEXT NOT NULL
    )
    ''');
  }

  // --- BAGIAN AKUN PENGGUNA ---
  
  // Simpan data user baru
  Future<int> registerUser(String name, String email, String password) async {
    final db = await instance.database;
    return await db.insert('users', {'name': name, 'email': email, 'password': password});
  }

  // Cek kecocokan email dan password
  Future<bool> loginUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'email = ? AND password = ?', whereArgs: [email, password]);
    return result.isNotEmpty;
  }

  // Ambil nama user untuk ditampilkan di Home
  Future<String> getUserName(String email) async {
    final db = await instance.database;
    final result = await db.query('users', columns: ['name'], where: 'email = ?', whereArgs: [email]);
    return result.isNotEmpty ? result.first['name'] as String : "Petani";
  }

  // --- CRUD DATA PANEN (CORE FEATURE) ---
  
  // Tambah data panen
  Future<int> create(Harvest harvest) async {
    final db = await instance.database;
    return await db.insert('harvests', harvest.toMap());
  }
  
  // Baca semua data panen (urutan tanggal terbaru)
  Future<List<Harvest>> readAllHarvests() async {
    final db = await instance.database;
    final result = await db.query('harvests', orderBy: 'date DESC');
    return result.map((json) => Harvest.fromMap(json)).toList();
  }
  
  // Edit data panen
  Future<int> update(Harvest harvest) async {
    final db = await instance.database;
    return await db.update('harvests', harvest.toMap(), where: 'id = ?', whereArgs: [harvest.id]);
  }
  
  // Hapus data panen
  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('harvests', where: 'id = ?', whereArgs: [id]);
  }

  // --- FITUR TAMBAHAN: MANAJEMEN LAHAN ---
  
  Future<int> addLand(String name, String area, String crop, String date) async {
    final db = await instance.database;
    return await db.insert('lands', {'name': name, 'area': area, 'current_crop': crop, 'status': 'Ditanami', 'date': date});
  }
  
  Future<List<Map<String, dynamic>>> readAllLands() async {
    final db = await instance.database;
    return await db.query('lands', orderBy: 'date DESC');
  }
  
  Future<int> deleteLand(int id) async {
    final db = await instance.database;
    return await db.delete('lands', where: 'id = ?', whereArgs: [id]);
  }

  // --- FITUR TAMBAHAN: INVENTARIS ---
  
  Future<int> addInventory(String name, String type, String qty, String date) async {
    final db = await instance.database;
    return await db.insert('inventory', {'name': name, 'type': type, 'quantity': qty, 'notes': '-', 'date': date});
  }
  
  Future<List<Map<String, dynamic>>> readAllInventory() async {
    final db = await instance.database;
    return await db.query('inventory', orderBy: 'date DESC');
  }
  
  Future<int> deleteInventory(int id) async {
    final db = await instance.database;
    return await db.delete('inventory', where: 'id = ?', whereArgs: [id]);
  }

  // --- LOGIKA STATISTIK DASHBOARD ---
  
  // Hitung total berat panen dan keuntungan
  Future<Map<String, dynamic>> calculateStats() async {
    final db = await instance.database;
    final result = await db.query('harvests');
    double totalWeight = 0;
    int totalCost = 0;
    for (var item in result) {
      String wStr = (item['weight'] as String).replaceAll(RegExp(r'[^0-9.]'), '');
      totalWeight += double.tryParse(wStr) ?? 0;
      totalCost += (item['cost'] as int);
    }
    return {'totalWeight': totalWeight, 'totalCost': totalCost};
  }

  // Cari tanaman paling untung dan paling sering ditanam
  Future<Map<String, String>> getTopStats() async {
    final db = await instance.database;
    try {
      final profitQuery = await db.rawQuery('SELECT crop_name, SUM(cost) as total_profit FROM harvests GROUP BY crop_name ORDER BY total_profit DESC LIMIT 1');
      final freqQuery = await db.rawQuery('SELECT crop_name, COUNT(*) as frequency FROM harvests GROUP BY crop_name ORDER BY frequency DESC LIMIT 1');

      return {
        'topProfit': profitQuery.isNotEmpty ? "${profitQuery.first['crop_name']}" : "-",
        'topFreq': freqQuery.isNotEmpty ? "${freqQuery.first['crop_name']}" : "-"
      };
    } catch (e) {
      return {'topProfit': '-', 'topFreq': '-'};
    }
  }
}