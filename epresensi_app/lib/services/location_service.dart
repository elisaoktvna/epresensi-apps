import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationService {
  // ======================================================================
  // 1. FUNGSI MENGAMBIL LOKASI HP SAAT INI (BESERTA CEK IZIN/PERMISSION)
  // ======================================================================
  static Future<Position?> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Cek apakah GPS di HP menyala
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Jika GPS mati, kembalikan error (bisa ditangkap oleh UI nanti)
      return Future.error('GPS pada perangkat belum diaktifkan.');
    }

    // Cek status izin lokasi aplikasi
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Jika belum diizinkan, minta izin ke user (muncul pop-up Android)
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Izin akses lokasi ditolak.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Jika user memilih "Don't ask again", beri peringatan
      return Future.error(
          'Izin lokasi ditolak permanen. Buka pengaturan HP untuk mengubahnya.');
    }

    // Jika semua izin aman, ambil koordinat saat ini dengan akurasi tinggi (Fix Error v10)
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // ======================================================================
  // 2. FUNGSI MENGHITUNG JARAK ANTARA USER DENGAN KANTOR (DALAM METER)
  // ======================================================================
  static double calculateDistance(
      double userLat, double userLng, double officeLat, double officeLng) {
    // Fungsi bawaan Geolocator yang sangat akurat menghitung jarak 2 titik
    double distanceInMeters =
        Geolocator.distanceBetween(userLat, userLng, officeLat, officeLng);

    return distanceInMeters;
  }

  // ======================================================================
  // 3. FUNGSI MEMBUKA GOOGLE MAPS (SYARAT AWAL UJIKOM)
  // ======================================================================
  // Ini tetap kita buat untuk berjaga-jaga jika asesor meminta fitur
  // "Direct (lempar) ke Google Maps untuk cek rute"
  static Future<void> openGoogleMapsRoute(
      double startLat, double startLng, double destLat, double destLng) async {
    
    // URL resmi Google Maps Direction untuk membuka rute navigasi luar aplikasi
    final String googleMapsUrl =
        "https://www.google.com/maps/dir/?api=1&origin=$startLat,$startLng&destination=$destLat,$destLng&travelmode=driving";

    final Uri url = Uri.parse(googleMapsUrl);

    // Cek apakah HP mendukung/bisa membuka link tersebut
    if (await canLaunchUrl(url)) {
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication, // Memaksa buka di aplikasi Maps bawaan HP
      );
    } else {
      throw 'Tidak dapat membuka Google Maps.';
    }
  }
}