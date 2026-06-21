import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../routes/app_routes.dart';
import '../../utils/constants.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  // Fungsi Logout untuk menghapus sesi login
  void _logoutProcess(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Menghapus semua data sesi
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgWhite,
      appBar: AppBar(
        title: const Text(
          'ADMIN DASHBOARD',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppConstants.primaryGradient,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _logoutProcess(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Text
              const Text(
                'Halo, Admin Kelola 👋',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppConstants.textBlack),
              ),
              const Text(
                'Silakan pilih menu manajemen di bawah ini.',
                style: TextStyle(fontSize: 14, color: AppConstants.textGrey),
              ),
              const SizedBox(height: 30),

              // Grid Menu Konten
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  children: [
                    // Menu 1: Set Lokasi Kantor
                    _buildMenuCard(
                      context,
                      title: 'Lokasi Kantor',
                      // IKON DIGANTI KE Icons.add_location_rounded AGAR TIDAK ERROR
                      icon: Icons.add_location_rounded,
                      color: AppConstants.primaryDark,
                      onTap: () {
                        // Arahkan ke halaman Set Location
                        Navigator.pushNamed(context, AppRoutes.setLocation);
                      },
                    ),

                    // Menu 2: Riwayat Presensi Pegawai (Opsional UI)
                    _buildMenuCard(
                      context,
                      title: 'Riwayat Pegawai',
                      icon: Icons.assignment_outlined,
                      color: Colors.blue[700]!,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Fitur Riwayat dikelola otomatis oleh sistem database.')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pembantu untuk membuat kotak menu yang estetik
  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: color),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.textBlack),
            ),
          ],
        ),
      ),
    );
  }
}