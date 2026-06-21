import 'package:flutter/material.dart';
// Mengimpor inisialisasi format tanggal lokal bahasa Indonesia
import 'package:intl/date_symbol_data_local.dart';
import 'routes/app_routes.dart';
import 'utils/constants.dart';

void main() async {
  // Memastikan semua komponen widget Flutter terinisialisasi dengan baik sebelum aplikasi berjalan
  WidgetsFlutterBinding.ensureInitialized();
  
  // Menginisialisasi data format tanggal untuk wilayah/bahasa Indonesia ('id_ID')
  await initializeDateFormatting('id_ID', null);

  runApp(const EPresensiApp());
}

class EPresensiApp extends StatelessWidget {
  const EPresensiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Presensi Polije',
      debugShowCheckedModeBanner: false, // Menghilangkan tulisan DEBUG di pojok kanan atas UI
      
      // Mengatur tema universal aplikasi menggunakan warna konstan yang telah dibuat
      theme: ThemeData(
        scaffoldBackgroundColor: AppConstants.bgWhite,
        primaryColor: AppConstants.primaryDark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppConstants.primaryDark,
          primary: AppConstants.primaryDark,
        ),
        useMaterial3: true, // Mengaktifkan komponen UI Material 3 yang modern
      ),
      
      // Menentukan halaman awal saat aplikasi pertama kali dibuka (Splash Screen)
      initialRoute: AppRoutes.splash,
      
      // Memanggil daftar rute halaman yang sudah didaftarkan sebelumnya
      routes: AppRoutes.getRoutes(),
    );
  }
}