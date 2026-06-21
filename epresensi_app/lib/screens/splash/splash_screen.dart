import 'package:flutter/material.dart';
import 'dart:async';
import '../../routes/app_routes.dart';
import '../../utils/constants.dart';

// Tambahkan SingleTickerProviderStateMixin untuk mengaktifkan animasi
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Mengatur durasi animasi (2 detik)
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Memberikan efek lengkungan animasi agar terlihat natural (easeInOut)
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    // Memulai animasi
    _animationController.forward();

    // Berpindah ke halaman Onboarding setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
    });
  }

  @override
  void dispose() {
    // Wajib menghapus controller animasi saat pindah halaman agar memori tidak bocor
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppConstants.primaryGradient, // Memanggil gradasi hijau dari constants
        ),
        child: Center(
          // Membungkus Column dengan ScaleTransition & FadeTransition
          child: ScaleTransition(
            scale: _animation,
            child: FadeTransition(
              opacity: _animation,
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.fingerprint, 
                    size: 100, 
                    color: Colors.white
                  ),
                  SizedBox(height: 20),
                  Text(
                    'E-PRESENSI',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 3,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'by : elss', // Credit nama kamu tetap ada!
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}