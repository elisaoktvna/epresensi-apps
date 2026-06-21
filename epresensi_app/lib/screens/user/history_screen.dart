import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../utils/constants.dart';
import '../../services/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _historyData = [];
  bool _isLoading = true;
  final DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchHistoryData();
  }

  // Mengambil data histori absen dari SQLite berdasarkan ID user yang login
  void _fetchHistoryData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int userId = prefs.getInt('userId') ?? 0;
    
    var data = await DatabaseHelper.instance.getHistoriUser(userId);
    
    setState(() {
      _historyData = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Format bulan untuk header kalender
    String currentMonth = DateFormat('MMMM yyyy', 'id_ID').format(_now);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7FA),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Riwayat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: AppConstants.primaryDark)),
            Text('Aktivitas Presensi Anda', style: TextStyle(fontSize: 14, color: AppConstants.textGrey)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade300)),
            child: IconButton(
              icon: const Icon(Icons.filter_list_rounded, color: AppConstants.primaryDark),
              onPressed: () {
                // Fitur filter bisa dikembangkan nanti
              },
            ),
          )
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          
          // STRIP KALENDER (Visual Header)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text(currentMonth, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppConstants.textBlack)),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.chevron_left_rounded, color: AppConstants.textGrey),
                        Icon(Icons.chevron_right_rounded, color: AppConstants.textGrey),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Membuat 5 hari terakhir secara dinamis untuk tampilan kalender
                    for (int i = 4; i >= 0; i--)
                      _buildDateItem(
                        DateFormat('E', 'id_ID').format(_now.subtract(Duration(days: i))),
                        DateFormat('dd').format(_now.subtract(Duration(days: i))),
                        i == 0, // Hari ini aktif (biru/hijau)
                      ),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 25),
          
          // LIST RIWAYAT DINAMIS
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : _historyData.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history_toggle_off_rounded, size: 80, color: Colors.grey.shade300),
                          const SizedBox(height: 15),
                          const Text('Belum ada riwayat presensi.', style: TextStyle(color: AppConstants.textGrey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _historyData.length,
                      itemBuilder: (context, index) {
                        var item = _historyData[index];
                        
                        // Menentukan UI berdasarkan tipe absen (Masuk / Pulang)
                        bool isMasuk = item['status'] == 'Masuk';
                        String title = 'Presensi ${item['status']}';
                        
                        // Format tanggal yang tersimpan dari SQLite
                        DateTime parsedDate = DateTime.parse(item['tanggal']);
                        String displayDate = DateFormat('dd MMMM yyyy', 'id_ID').format(parsedDate);
                        String displayTime = '${item['jam']} WIB • $displayDate';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: _HistoryCard(
                            title: title,
                            time: displayTime,
                            status: 'Berhasil', // Bisa dimodif pakai logika jam keterlambatan nanti
                            statusColor: isMasuk ? const Color(0xFF28C76F) : Colors.blue,
                            icon: isMasuk ? Icons.login_rounded : Icons.logout_rounded,
                            indicatorColor: isMasuk ? const Color(0xFF28C76F) : Colors.blue,
                          ),
                        );
                      },
                    ),
          )
        ],
      ),
    );
  }

  Widget _buildDateItem(String day, String date, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        color: isActive ? AppConstants.primaryDark : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        boxShadow: isActive ? [BoxShadow(color: AppConstants.primaryDark.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))] : null,
      ),
      child: Column(
        children: [
          Text(day, style: TextStyle(fontSize: 12, color: isActive ? Colors.white : AppConstants.textGrey)),
          const SizedBox(height: 5),
          Text(date, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isActive ? Colors.white : AppConstants.textBlack)),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final String title, time, status;
  final Color statusColor, indicatorColor;
  final IconData icon;

  const _HistoryCard({
    required this.title, required this.time, required this.status, 
    required this.statusColor, required this.icon, required this.indicatorColor
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          // Garis Indikator Kiri
          Container(
            width: 6,
            height: 90,
            decoration: BoxDecoration(
              color: indicatorColor,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
            ),
          ),
          const SizedBox(width: 15),
          // Ikon Bulat
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: indicatorColor.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: indicatorColor),
          ),
          const SizedBox(width: 15),
          // Teks Utama
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppConstants.textBlack)),
                    Container(
                      margin: const EdgeInsets.only(right: 15),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: Text(status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                const SizedBox(height: 5),
                Text(time, style: const TextStyle(color: AppConstants.textGrey, fontSize: 13)),
                const SizedBox(height: 5),
                const Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: AppConstants.textGrey),
                    SizedBox(width: 4),
                    Text('Politeknik Negeri Jember', style: TextStyle(color: AppConstants.textGrey, fontSize: 12)),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}