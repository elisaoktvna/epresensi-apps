import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('epresensi.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Buka database, jika belum ada otomatis memanggil _createDB
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // 1. Buat Tabel Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    // 2. Buat Tabel Presensi (Histori)
    await db.execute('''
      CREATE TABLE presensi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        jam TEXT NOT NULL,
        status TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL
      )
    ''');

    // 3. Buat Tabel Lokasi Kantor (Untuk Geofencing/Radius Admin)
    await db.execute('''
      CREATE TABLE office_location (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        radius REAL NOT NULL
      )
    ''');

    // MENGISI DATA AWAL (SEEDING)
    await db.execute('''
      INSERT INTO users (nama, email, password, role) 
      VALUES ('Admin Utama', 'admin@admin.com', 'admin123', 'admin')
    ''');
    
    await db.execute('''
      INSERT INTO users (nama, email, password, role) 
      VALUES ('Pegawai Satu', 'user@user.com', 'user123', 'user')
    ''');
  }

  // ====================================================
  // FUNGSI UNTUK AUTENTIKASI & USER (LOGIN, REGISTER, EDIT)
  // ====================================================

  // Fungsi Register / Tambah User
  Future<int> registerUser(Map<String, dynamic> user) async {
    final db = await instance.database;
    return await db.insert('users', user);
  }

  // Fungsi Login (Cek email dan password)
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  // Fungsi Ambil Data 1 User (Untuk halaman Profil)
  Future<Map<String, dynamic>?> getUser(int id) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return result.first;
    return null;
  }

  // Fungsi Edit Profil User
  Future<int> updateProfile(int id, String nama, String email) async {
    final db = await instance.database;
    return await db.update(
      'users',
      {'nama': nama, 'email': email},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ====================================================
  // FUNGSI UNTUK PRESENSI USER (INSERT ABSEN & LIHAT HISTORI)
  // ====================================================

  // Fungsi Simpan Absen Masuk/Pulang
  Future<int> insertPresensi(Map<String, dynamic> presensi) async {
    final db = await instance.database;
    return await db.insert('presensi', presensi);
  }

  // Fungsi Ambil Histori Presensi berdasarkan ID User (List)
  Future<List<Map<String, dynamic>>> getHistoriUser(int userId) async {
    final db = await instance.database;
    return await db.query(
      'presensi', 
      where: 'user_id = ?', 
      whereArgs: [userId],
      orderBy: 'id DESC' // Urutkan dari yang paling baru
    );
  }

  // ====================================================
  // FUNGSI UNTUK ADMIN (SET & AMBIL KOORDINAT KANTOR)
  // ====================================================

  // Fungsi Simpan atau Update Titik Lokasi Kantor
  Future<int> setOfficeLocation(double lat, double lng, double radius) async {
    final db = await instance.database;
    final result = await db.query('office_location');
    
    if (result.isNotEmpty) {
      // Jika sudah ada lokasinya, maka update saja
      return await db.update(
        'office_location',
        {'latitude': lat, 'longitude': lng, 'radius': radius},
        where: 'id = ?',
        whereArgs: [result.first['id']],
      );
    } else {
      // Jika belum pernah di-set, insert baru
      return await db.insert('office_location', {
        'latitude': lat, 'longitude': lng, 'radius': radius
      });
    }
  }

  // Fungsi Mengambil Koordinat Kantor Saat User Mau Absen
  Future<Map<String, dynamic>?> getOfficeLocation() async {
    final db = await instance.database;
    final result = await db.query('office_location', limit: 1);
    if (result.isNotEmpty) return result.first;
    return null;
  }

  // Fungsi Memperbarui atau menyimpan data lokasi kantor
  Future<int> updateOfficeLocation(double lat, double lng, double radius) async {
    Database db = await instance.database;
    
    // Cek apakah data sudah ada
    List<Map<String, dynamic>> existing = await db.query('office_location');
    
    if (existing.isEmpty) {
      // Jika belum ada, buat baru
      return await db.insert('office_location', {
        'latitude': lat,
        'longitude': lng,
        'radius': radius
      });
    } else {
      // Jika sudah ada, update data yang pertama (karena kantor pusat cuma 1)
      int id = existing.first['id'];
      return await db.update(
        'office_location',
        {
          'latitude': lat,
          'longitude': lng,
          'radius': radius
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }
}