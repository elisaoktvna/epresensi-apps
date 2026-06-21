import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../../utils/constants.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      "title": "Selamat Datang di E-Presensi",
      "subtitle": "Solusi cerdas untuk manajemen kehadiran karyawan.",
      "image": "assets/onb1.png",
    },
    {
      "title": "Presensi Real-time",
      "subtitle": "Menggunakan lokasi akurat untuk memastikan kehadiran Anda di kantor.",
      "image": "assets/onb2.png",
    },
    {
      "title": "Catat Jam Masuk & Pulang Dengan Mudah",
      "subtitle": "Efisiensi dalam genggaman Anda setiap hari.",
      "image": "assets/onb3.png",
    },
    {
      "title": "Ubah Data Profil Kapan Saja",
      "subtitle": "Keamanan data Anda adalah prioritas utama kami.",
      "image": "assets/onb4.png",
    },
    {
      "title": "Integrasi Google Maps",
      "subtitle": "Cek Rute ke Kantor Langsung dari aplikasi.",
      "image": "assets/onb5.png",
    },
    {
      "title": "Siap Untuk Memulai Hari Anda?",
      "subtitle": "Mulai perjalanan profesional Anda bersama kami.",
      "image": "assets/onb6.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Area Konten Utama (Gambar & Teks)
            Expanded(
              flex: 4, 
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (value) {
                  setState(() {
                    _currentPage = value;
                  });
                },
                itemCount: _onboardingData.length,
                itemBuilder: (context, index) {
                  // Cek apakah halaman ini sedang aktif
                  bool isActive = index == _currentPage;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // --- BAGIAN GAMBAR ANIMASI, RESPONSIVE & ROUNDED ---
                      Expanded(
                        child: AnimatedScale(
                          scale: isActive ? 1.0 : 0.8, // Membesar jika aktif, mengecil jika tidak
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutQuint,
                          child: Center(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                              decoration: BoxDecoration(
                                // LENGKUNGAN DIPERBESAR JADI 35
                                borderRadius: BorderRadius.circular(35),
                                boxShadow: [
                                  if (isActive) 
                                    BoxShadow(
                                      color: AppConstants.primaryDark.withOpacity(0.2),
                                      blurRadius: 25,
                                      spreadRadius: 2,
                                      offset: const Offset(0, 15),
                                    )
                                ],
                              ),
                              child: ClipRRect(
                                // WAJIB SAMA DENGAN BORDERRADIUS DI ATAS
                                borderRadius: BorderRadius.circular(35),
                                child: Image.asset(
                                  _onboardingData[index]["image"]!,
                                  // KUNCI UTAMA: Ubah jadi cover agar ujung tajamnya terpotong lengkungan
                                  fit: BoxFit.cover, 
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // ------------------------------------------

                      const SizedBox(height: 20),

                      // Bagian Teks Judul
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Text(
                          _onboardingData[index]["title"]!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24, 
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textBlack,
                            height: 1.2,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // Bagian Teks Subtitle
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Text(
                          _onboardingData[index]["subtitle"]!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppConstants.textGrey,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  );
                },
              ),
            ),

            // Bagian Bawah: Indikator & Tombol
            Expanded(
              flex: 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _onboardingData.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index 
                              ? AppConstants.primaryDark 
                              : Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  
                  const Spacer(),

                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppConstants.primaryGradient,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: AppConstants.primaryDark.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            )
                          ]
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            if (_currentPage == _onboardingData.length - 1) {
                              Navigator.pushReplacementNamed(context, AppRoutes.login);
                            } else {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 500), 
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent, 
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          child: Text(
                            _currentPage == _onboardingData.length - 1 
                                ? "Mulai Sekarang" 
                                : "Lanjut",
                            style: const TextStyle(
                              fontSize: 18, 
                              fontWeight: FontWeight.bold, 
                              color: Colors.white
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}