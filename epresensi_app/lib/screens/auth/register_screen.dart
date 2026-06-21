import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../../utils/constants.dart';
import '../../services/database_helper.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _isPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;

  // --- LOGIKA REGISTRASI ---
  Future<void> _registerProcess() async {
    String nama = _namaController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text;
    String confirmPassword = _confirmPasswordController.text;

    // 1. Validasi Input Kosong
    if (nama.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua kolom wajib diisi!'), backgroundColor: Colors.red),
      );
      return;
    }

    // 2. Validasi Kecocokan Password
    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kata sandi dan konfirmasi tidak cocok!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 3. Simpan ke SQLite melalui DatabaseHelper (Otomatis role: 'user')
      // Catatan: Pastikan kamu sudah punya fungsi registerUser di database_helper.dart
      int result = await DatabaseHelper.instance.registerUser({
        'nama': nama,
        'email': email,
        'password': password,
        'role': 'user' // Default role yang daftar dari form
      });

      setState(() => _isLoading = false);

      if (result > 0) {
        // Jika berhasil, munculkan pesan sukses dan kembali ke halaman Login
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi Berhasil! Silakan Login.'), backgroundColor: Colors.green),
        );
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      } else {
        // Jika gagal (misal email sudah terdaftar)
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email sudah terdaftar atau terjadi kesalahan!'), backgroundColor: Colors.orange),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Widget bantuan untuk membuat form input agar kodenya lebih rapi
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    bool isHidden = false,
    VoidCallback? toggleVisibility,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ]
      ),
      child: TextField(
        controller: controller,
        obscureText: isHidden,
        keyboardType: isPassword ? TextInputType.text : TextInputType.emailAddress,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: Icon(icon, color: AppConstants.primaryDark),
          suffixIcon: isPassword 
            ? IconButton(
                icon: Icon(isHidden ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                onPressed: toggleVisibility,
              )
            : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgWhite,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Tombol Back
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5, offset: const Offset(0, 2))
                      ]
                    ),
                    child: const Icon(Icons.arrow_back, color: AppConstants.textBlack),
                  ),
                ),
                const SizedBox(height: 30),

                // Header Teks
                const Text(
                  'Buat Akun 📝',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textBlack,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Daftarkan diri Anda untuk mulai mencatat kehadiran setiap hari.',
                  style: TextStyle(
                    fontSize: 16, 
                    color: AppConstants.textGrey,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),
                
                // Form Input Menggunakan Widget Bantuan
                _buildTextField(
                  controller: _namaController,
                  hintText: 'Nama Lengkap',
                  icon: Icons.person_outline,
                ),
                _buildTextField(
                  controller: _emailController,
                  hintText: 'Email Instansi',
                  icon: Icons.email_outlined,
                ),
                _buildTextField(
                  controller: _passwordController,
                  hintText: 'Kata Sandi',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  isHidden: _isPasswordHidden,
                  toggleVisibility: () => setState(() => _isPasswordHidden = !_isPasswordHidden),
                ),
                _buildTextField(
                  controller: _confirmPasswordController,
                  hintText: 'Konfirmasi Sandi',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  isHidden: _isConfirmPasswordHidden,
                  toggleVisibility: () => setState(() => _isConfirmPasswordHidden = !_isConfirmPasswordHidden),
                ),
                
                const SizedBox(height: 20),
                
                // Tombol Daftar
                SizedBox(
                  width: double.infinity,
                  height: 55,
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
                      onPressed: _isLoading ? null : _registerProcess,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: _isLoading 
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Daftar',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                
                // Tombol Pindah ke Login
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Sudah punya akun? ', style: TextStyle(color: AppConstants.textGrey)),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text(
                        'Masuk di sini',
                        style: TextStyle(color: AppConstants.primaryDark, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}