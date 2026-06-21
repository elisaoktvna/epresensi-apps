import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/constants.dart';
import '../../services/location_service.dart';
import '../../services/database_helper.dart';

class MapScreen extends StatefulWidget {
  final String tipeAbsen; // Untuk membedakan 'Masuk' atau 'Pulang'
  
  const MapScreen({super.key, this.tipeAbsen = 'Masuk'});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late Timer _timer;
  DateTime _currentTime = DateTime.now();

  bool _isLoadingLocation = true;
  double _distance = 0.0;
  bool _isInRadius = false;
  String _locationMessage = "Sedang mencari lokasi Anda...";

  @override
  void initState() {
    super.initState();
    // 1. Jalankan Jam Live
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });

    // 2. Mulai lacak GPS saat halaman dibuka
    _fetchUserLocationAndCalculate();
  }

  Future<void> _fetchUserLocationAndCalculate() async {
    try {
      // Ambil data lokasi kantor dari SQLite
      var officeData = await DatabaseHelper.instance.getOfficeLocation();
      
      if (officeData == null) {
        setState(() {
          _isLoadingLocation = false;
          _locationMessage = "Admin belum mengatur lokasi kantor!";
        });
        return;
      }

      double officeLat = officeData['latitude'];
      double officeLng = officeData['longitude'];
      double maxRadius = officeData['radius'];

      // Ambil lokasi GPS User saat ini
      var userPosition = await LocationService.getCurrentPosition();
      
      if (userPosition != null) {
        // Hitung jarak
        double distance = LocationService.calculateDistance(
          userPosition.latitude, 
          userPosition.longitude, 
          officeLat, 
          officeLng
        );

        setState(() {
          _distance = distance;
          _isInRadius = distance <= maxRadius; // True jika jarak di bawah radius
          _isLoadingLocation = false;
          
          if (_isInRadius) {
            _locationMessage = "Jarak Anda: ${distance.toStringAsFixed(1)} meter\nAnda berada di dalam area kantor.";
          } else {
            _locationMessage = "Jarak Anda: ${distance.toStringAsFixed(1)} meter\nAnda berada di LUAR area kantor (Maks: $maxRadius m).";
          }
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
        _locationMessage = "Gagal mendapatkan GPS: $e";
      });
    }
  }

  Future<void> _submitPresensi() async {
    if (!_isInRadius) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda berada di luar jangkauan area absen!'), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      // Ambil ID User yang sedang login
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int userId = prefs.getInt('userId') ?? 0;

      // Ambil posisi terakhir untuk disimpan
      var pos = await LocationService.getCurrentPosition();

      // Format Waktu
      String tanggal = DateFormat('yyyy-MM-dd').format(_currentTime);
      String jam = DateFormat('HH:mm:ss').format(_currentTime);

      // Simpan ke SQLite
      Map<String, dynamic> dataPresensi = {
        'user_id': userId,
        'tanggal': tanggal,
        'jam': jam,
        'status': widget.tipeAbsen, // 'Masuk' atau 'Pulang'
        'latitude': pos?.latitude ?? 0.0,
        'longitude': pos?.longitude ?? 0.0,
      };

      await DatabaseHelper.instance.insertPresensi(dataPresensi);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Presensi ${widget.tipeAbsen} Berhasil!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context); // Kembali ke beranda
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi Kesalahan: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(_currentTime);
    String formattedTime = DateFormat('HH.mm.ss').format(_currentTime);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppConstants.textBlack, size: 20),
            onPressed: () => Navigator.pop(context), 
          ),
        ),
        title: Text('Presensi ${widget.tipeAbsen}', style: const TextStyle(color: AppConstants.primaryDark, fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          // 1. AREA PETA
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 300,
            child: Container(
              color: Colors.grey[300],
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on, color: _isInRadius ? Colors.green : Colors.red, size: 50),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)]),
                        child: _isLoadingLocation 
                          ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(_isInRadius ? 'Lokasi Valid' : 'Lokasi Terlalu Jauh', style: TextStyle(fontWeight: FontWeight.bold, color: _isInRadius ? Colors.green : Colors.red)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2. KARTU INFORMASI DI BAGIAN BAWAH
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 340,
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 20),
                  
                  const Text('Status Geofencing', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppConstants.textBlack)),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _isLoadingLocation ? Icons.satellite_alt_rounded : (_isInRadius ? Icons.verified_user_rounded : Icons.error_outline_rounded), 
                        color: _isLoadingLocation ? Colors.orange : (_isInRadius ? AppConstants.primaryDark : Colors.red), 
                        size: 20
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _locationMessage,
                          style: TextStyle(color: Colors.grey[700], height: 1.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Waktu Saat Ini
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: const Color(0xFFF5F7FA), borderRadius: BorderRadius.circular(15)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), shape: BoxShape.circle),
                              child: const Icon(Icons.access_time_rounded, color: AppConstants.primaryDark),
                            ),
                            const SizedBox(width: 15),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(formattedTime, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppConstants.textBlack)),
                                Text(formattedDate, style: const TextStyle(fontSize: 12, color: AppConstants.textGrey)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Tombol Konfirmasi Absen
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      // Tombol mati jika loading atau di luar radius
                      onPressed: (_isLoadingLocation || !_isInRadius) ? null : _submitPresensi,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isInRadius ? AppConstants.primaryDark : Colors.grey,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      icon: const Icon(Icons.fingerprint_rounded, color: Colors.white),
                      label: Text(
                        _isLoadingLocation ? 'Mencari Sinyal GPS...' : 'Konfirmasi Presensi', 
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}