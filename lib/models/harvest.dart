class Harvest {
  // Definisi atribut data (harus sesuai tipe data di database)
  final int? id;
  final String cropName;
  final String weight;
  final String date;
  final int cost;         // Biaya operasional (Rp)
  final String landArea;  // Luas area tanam
  final String notes;     // Catatan khusus
  final String location;

  Harvest({
    this.id,
    required this.cropName,
    required this.weight,
    required this.date,
    required this.cost,
    required this.landArea,
    required this.notes,
    required this.location,
  });

  // Factory Method: Mengubah data mentah dari Database (Map) menjadi Object Dart
  // Digunakan saat mengambil data (Read)
  factory Harvest.fromMap(Map<String, dynamic> json) => Harvest(
    id: json['id'],
    cropName: json['crop_name'],
    weight: json['weight'],
    date: json['date'],
    cost: json['cost'],
    landArea: json['land_area'],
    notes: json['notes'],
    location: json['location'] ?? 'Lahan Utama',
  );

  // Method: Mengubah Object Dart menjadi Map
  // Digunakan saat menyimpan data (Create/Update)
  Map<String, dynamic> toMap() => {
    'id': id,
    'crop_name': cropName,
    'weight': weight,
    'date': date,
    'cost': cost,
    'land_area': landArea,
    'notes': notes,
    'location': location,
  };
}