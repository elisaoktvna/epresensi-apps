import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../services/location_service.dart';
import '../../services/database_helper.dart';

class SetLocationScreen extends StatefulWidget {
  const SetLocationScreen({super.key});

  @override
  State<SetLocationScreen> createState() => _SetLocationScreenState();
}

class _SetLocationScreenState extends State<SetLocationScreen> {
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();
  final TextEditingController _radiusController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentOfficeLocation(); // Memuat data koordinat lama saat halaman dibuka
  }

  // Mengambil data koordinat kantor yang sudah tersimpan sebelumnya di SQLite
  void _loadCurrentOfficeLocation() async {
    var office = await DatabaseHelper.instance.getOfficeLocation();
    if (office != null) {
      setState(() {
        _latController.text = office['latitude'].toString();
        _lngController.text = office['longitude'].toString();
        _radiusController.text = office['radius'].toString();
      });
    }
  }

  // FITUR SAKTI: Menangkap koordinat GPS HP Admin secara otomatis
  void _getCurrentAdminLocation() async {
    setState(() => _isLoading = true);
    try {
      var position = await LocationService.getCurrentPosition();
      if (position != null) {
        setState(() {
          _latController.text = position.latitude.toString();
          _lngController.text = position.longitude.toString();
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Koordinat lokasi berhasil diambil!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil lokasi: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Menyimpan koordinat kantor baru ke SQLite
  void _saveLocation() async {
    if (_latController.text.isEmpty || _lngController.text.isEmpty || _radiusController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua kolom data lokasi wajib diisi!'), backgroundColor: Colors.orange),
      );
      return;
    }

    double lat = double.parse(_latController.text);
    double lng = double.parse(_lngController.text);
    double radius = double.parse(_radiusController.text);

    await DatabaseHelper.instance.updateOfficeLocation(lat, lng, radius);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lokasi zona kantor berhasil diperbarui!'), backgroundColor: Colors.green),
    );
    Navigator.pop(context); // Kembali ke Dashboard Admin
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgWhite,
      appBar: AppBar(
        title: const Text('PENGATURAN ZONA KANTOR', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
        centerTitle: true,
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppConstants.primaryGradient)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tentukan Koordinat Pusat 📍',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppConstants.textBlack),
              ),
              const SizedBox(height: 5),
              const Text(
                'Pegawai hanya dapat melakukan presensi jika berada di dalam radius zona ini.',
                style: TextStyle(fontSize: 14, color: AppConstants.textGrey),
              ),
              const SizedBox(height: 35),

              // Input Latitude
              _buildInputLabel('Latitude (Garis Lintang)'),
              _buildLocationField(_latController, 'Contoh: -8.123456', Icons.location_on_outlined),

              // Input Longitude
              _buildInputLabel('Longitude (Garis Bujur)'),
              _buildLocationField(_lngController, 'Contoh: 113.123456', Icons.location_on_outlined),

              // Tombol Deteksi Otomatis via GPS
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _getCurrentAdminLocation,
                  icon: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location, color: AppConstants.primaryDark),
                  label: const Text('AMBIL LOKASI SEKARANG VIA GPS', style: TextStyle(color: AppConstants.primaryDark, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    side: const BorderSide(color: AppConstants.primaryDark, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // Input Radius Jangkauan
              _buildInputLabel('Radius Jangkauan Presensi (Meter)'),
              _buildLocationField(_radiusController, 'Contoh: 50', Icons.radar_outlined, isNumber: true),

              const SizedBox(height: 30),

              // Tombol Simpan Ke Database
              SizedBox(
                width: double.infinity,
                height: 55,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppConstants.primaryGradient,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ElevatedButton(
                    onPressed: _saveLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: const Text('SIMPAN ZONA LOKASI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textBlack, fontSize: 14),
      ),
    );
  }

  Widget _buildLocationField(TextEditingController controller, String hint, IconData icon, {bool isNumber = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: AppConstants.primaryDark),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }
}