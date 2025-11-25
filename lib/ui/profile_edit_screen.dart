import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  static const Color _primaryBlue = Color(0xFF1E3A8A);
  static const Color _darkBlue = Color(0xFF172554);
  static const Color _cardBackground = Color(0xFF222837);
  static const Color _textWhite = Color(0xFFFFFFFF);
  static const Color _textLight = Color(0xFFB0BEC5);
  static const Color _accentBlue = Color(0xFF4A6FA5);

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController(text: 'Nufail');
  final TextEditingController _emailController = TextEditingController(text: 'user@example.com');
  final TextEditingController _phoneController = TextEditingController(text: '+62 812 3456 7890');
  final TextEditingController _locationController = TextEditingController(text: 'Jakarta, Indonesia');
  final TextEditingController _departmentController = TextEditingController(text: 'IT');
  final TextEditingController _aboutController = TextEditingController(text: 'Ini adalah deskripsi profil pengguna atau bio. Di sini pengguna dapat menambahkan informasi tentang diri mereka, pengalaman kerja, atau informasi relevan lainnya.');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _departmentController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      // For now just pop, can be extended to save data
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _primaryBlue,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Edit Profil',
          style: GoogleFonts.poppins(
            color: _textWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: _textWhite),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: Text(
              'Simpan',
              style: GoogleFonts.poppins(
                color: _textWhite,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildTextField(_nameController, 'Nama', 'Masukkan nama Anda'),
                const SizedBox(height: 16),
                _buildTextField(_emailController, 'Email', 'Masukkan email Anda', keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 16),
                _buildTextField(_phoneController, 'Telepon', 'Masukkan nomor telepon Anda', keyboardType: TextInputType.phone),
                const SizedBox(height: 16),
                _buildTextField(_locationController, 'Lokasi', 'Masukkan lokasi Anda'),
                const SizedBox(height: 16),
                _buildTextField(_departmentController, 'Departemen', 'Masukkan departemen Anda'),
                const SizedBox(height: 16),
                _buildTextField(_aboutController, 'Tentang', 'Tulis sedikit tentang diri Anda', maxLines: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint, {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(color: _textWhite),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: _accentBlue),
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: _textLight),
        filled: true,
        fillColor: _cardBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Harap isi $label';
        }
        return null;
      },
    );
  }
}
