import 'package:flutter/material.dart';

class AppConstants {
  // Warna Utama (Emerald Green ke Lime Green)
  static const Color primaryDark = Color(0xFF059669); // Emerald
  static const Color primaryLight = Color(0xFF84CC16); // Lime
  
  // Warna Teks dan Background
  static const Color bgWhite = Color(0xFFF8FAFC);
  static const Color textBlack = Color(0xFF1E293B);
  static const Color textGrey = Color(0xFF64748B);

  // Gradasi Utama untuk Tombol dan Header
  static const Gradient primaryGradient = LinearGradient(
    colors: [primaryDark, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Batas Radius Absensi dalam Meter (Bisa diubah besok kalau asesor minta)
  static const double batasRadiusMeter = 50.0; 
}