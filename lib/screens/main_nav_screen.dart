import 'package:flutter/material.dart';
// Import halaman-halaman yang akan ditampilkan di menu bawah
import 'tabs/home_tab.dart';
import 'tabs/management_tab.dart';
import 'tabs/history_tab.dart';
import 'tabs/profile_tab.dart';

class MainNavScreen extends StatefulWidget {
  @override
  _MainNavScreenState createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0; // Menyimpan status halaman mana yang sedang aktif (0, 1, 2, atau 3)

  // Daftar halaman yang sesuai dengan urutan tombol di bawah
  final List<Widget> _pages = [
    HomeTab(),       // Index 0: Dashboard
    ManagementTab(), // Index 1: Input/Kelola Data
    HistoryTab(),    // Index 2: Riwayat & Laporan
    ProfileTab(),    // Index 3: Profil Akun
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Body akan berubah otomatis sesuai index yang dipilih
      body: _pages[_currentIndex],
      
      // Desain Navigasi Bawah (Bottom Navigation Bar)
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 1)
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          // Logika pindah halaman saat tombol diklik
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed, // Mengunci posisi agar 4 tombol muat
          selectedItemColor: Colors.green[800],
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Home'
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.edit_note),
              activeIcon: Icon(Icons.edit_document),
              label: 'Kelola'
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              activeIcon: Icon(Icons.history_edu),
              label: 'Riwayat'
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profil'
            ),
          ],
        ),
      ),
    );
  }
}