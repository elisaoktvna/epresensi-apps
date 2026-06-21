import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/constants.dart';
import '../../services/database_helper.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController(text: "081234567890");
  
  int? _userId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentData();
  }

  void _loadCurrentData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt('userId');
    var data = await DatabaseHelper.instance.getUser(_userId!);
    if (data != null) {
      setState(() {
        _namaController.text = data['nama'];
        _emailController.text = data['email'];
      });
    }
  }

  void _updateProcess() async {
    setState(() => _isLoading = true);
    await DatabaseHelper.instance.updateProfile(
      _userId!, 
      _namaController.text, 
      _emailController.text
    );
    
    // Update nama di SharedPreferences juga
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', _namaController.text);

    setState(() => _isLoading = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil diperbarui!')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Memisahkan logika inisial nama avatar agar tidak error parsing di NetworkImage
    String namaAvatar = _namaController.text.isNotEmpty ? _namaController.text : 'User';
    String urlFoto = "https://ui-avatars.com/api/?name=$namaAvatar&background=random";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Ubah Profil', style: TextStyle(color: AppConstants.primaryDark, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppConstants.textBlack),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            // AVATAR EDIT
            Center(
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade200, width: 2)),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(urlFoto),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: AppConstants.primaryDark, shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 40),

            // INPUT FIELDS
            _buildEditField('Nama Lengkap', _namaController, Icons.person_outline),
            _buildEditField('Email', _emailController, Icons.email_outlined),
            _buildEditField('Nomor Telepon', _phoneController, Icons.phone_android_outlined),

            const SizedBox(height: 50),

            // BUTTON SAVE
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _updateProcess,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Simpan Perubahan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppConstants.primaryDark),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: AppConstants.primaryDark, width: 2),
          ),
        ),
      ),
    );
  }
}