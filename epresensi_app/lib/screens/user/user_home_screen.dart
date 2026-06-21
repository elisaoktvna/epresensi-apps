import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../utils/constants.dart';
import '../../routes/app_routes.dart';
import 'map_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  String _userName = "Pegawai";
  late Timer _timer;
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // Menjalankan jam agar berdetak setiap detik
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  void _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? "Rizky Amalia";
    });
  }

  @override
  void dispose() {
    _timer.cancel(); // Matikan timer saat halaman ditutup
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Format Tanggal dan Jam
    String formattedDate =
        DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(_currentTime);
    String formattedTime = DateFormat('HH.mm.ss').format(_currentTime);

    return Scaffold(
      backgroundColor: const Color(
          0xFFF5F7FA), // Warna background abu-abu kebiruan yang soft
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, $_userName!',
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textBlack),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Junior Developer',
                        style: TextStyle(
                            fontSize: 14, color: AppConstants.textGrey),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.grey.withOpacity(0.1), blurRadius: 10)
                      ],
                    ),
                    child: const Icon(Icons.notifications_none_rounded,
                        color: AppConstants.primaryDark),
                  )
                ],
              ),
              const SizedBox(height: 25),

              // KARTU WAKTU (TIME CARD)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Column(
                  children: [
                    Text(formattedDate,
                        style: const TextStyle(
                            color: AppConstants.textGrey, fontSize: 14)),
                    const SizedBox(height: 5),
                    Text(
                      formattedTime,
                      style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryDark),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on_outlined,
                            color: Colors.green[400], size: 16),
                        const SizedBox(width: 5),
                        Text('Politeknik Negeri Jember (Di dalam area)',
                            style: TextStyle(
                                color: Colors.green[400], fontSize: 12)),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // TOMBOL ABSEN MASUK & PULANG
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const MapScreen(tipeAbsen: 'Masuk')),
                        );
                      },
                      child: Container(
                        height: 140,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF28C76F), Color(0xFF81F653)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                                color: const Color(0xFF28C76F).withOpacity(0.4),
                                blurRadius: 15,
                                offset: const Offset(0, 5))
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.login_rounded,
                                  color: Colors.white, size: 30),
                            ),
                            const SizedBox(height: 15),
                            const Text('Absen Masuk',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const MapScreen(tipeAbsen: 'Pulang')),
                        );
                      },
                      child: Container(
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey.withOpacity(0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 5))
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.logout_rounded,
                                  color: AppConstants.primaryDark, size: 30),
                            ),
                            const SizedBox(height: 15),
                            const Text('Absen Pulang',
                                style: TextStyle(
                                    color: AppConstants.primaryDark,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // RUTE KE KANTOR
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey.withOpacity(0.05), blurRadius: 15)
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.directions_car_filled_rounded,
                          color: Colors.blue),
                    ),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Rute ke Kantor',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppConstants.textBlack)),
                          SizedBox(height: 4),
                          Text('Buka di Google Maps',
                              style: TextStyle(
                                  color: AppConstants.textGrey, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        color: AppConstants.textGrey, size: 16),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // RINGKASAN BULAN INI
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Ringkasan Bulan Ini',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppConstants.textBlack)),
                  Icon(Icons.calendar_month_outlined,
                      color: AppConstants.textGrey),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey.withOpacity(0.05), blurRadius: 15)
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _SummaryItem(
                        value: '20',
                        label: 'Masuk',
                        color: AppConstants.primaryDark),
                    _SummaryItem(
                        value: '0', label: 'Sakit', color: Colors.grey),
                    _SummaryItem(
                        value: '1', label: 'Izin', color: Colors.orange),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _SummaryItem(
      {required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppConstants.textGrey)),
      ],
    );
  }
}
