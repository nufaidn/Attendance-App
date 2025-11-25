import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileScreen extends StatefulWidget {
  ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Data profil pengguna
  String userName = 'Nufail';
  String userEmail = 'user@example.com';
  String userPhone = '+62 812 3456 7890';
  String userLocation = 'Jakarta, Indonesia';
  String userDepartment = 'IT';
  String userAbout = 'Ini adalah deskripsi profil pengguna atau bio. Di sini pengguna dapat menambahkan informasi tentang diri mereka, pengalaman kerja, atau informasi relevan lainnya.';

  // Fungsi untuk memperbarui data profil
  void updateProfile({
    required String name,
    required String email,
    required String phone,
    required String location,
    required String department,
    required String about,
  }) {
    setState(() {
      userName = name;
      userEmail = email;
      userPhone = phone;
      userLocation = location;
      userDepartment = department;
      userAbout = about;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: _textWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Profil",
          style: GoogleFonts.poppins(
            color: _textWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: _textWhite),
            onPressed: () {
              // Navigasi ke halaman edit profil
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfileScreen(
                    name: userName,
                    email: userEmail,
                    phone: userPhone,
                    location: userLocation,
                    department: userDepartment,
                    about: userAbout,
                    onSave: updateProfile,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_primaryBlue, _darkBlue],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                
                // Profile Avatar
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _lightBlue, width: 3),
                  ),
                  child: const CircleAvatar(
                    radius: 60,
                    backgroundColor: _cardBackground,
                    child: Icon(Icons.person, size: 70, color: _textLight),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // User Name
                Text(
                  userName,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _textWhite,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // User Role
                Text(
                  'Karyawan',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: _lightBlue,
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Profile Information Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoItem(Icons.email, "Email", userEmail),
                      const SizedBox(height: 16),
                      _buildInfoItem(Icons.phone, "Telepon", userPhone),
                      const SizedBox(height: 16),
                      _buildInfoItem(Icons.location_on, "Lokasi", userLocation),
                      const SizedBox(height: 16),
                      _buildInfoItem(Icons.work, "Departemen", userDepartment),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // About Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Tentang",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _textWhite,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        userAbout,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: _textLight,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      icon: Icons.settings,
                      label: "Pengaturan",
                      onTap: () {
                        // Tambahkan navigasi ke halaman pengaturan
                      },
                    ),
                    _buildActionButton(
                      icon: Icons.help_outline,
                      label: "Bantuan",
                      onTap: () {
                        // Tambahkan navigasi ke halaman bantuan
                      },
                    ),
                    _buildActionButton(
                      icon: Icons.logout,
                      label: "Keluar",
                      onTap: () {
                        // Tambahkan fungsi logout
                        _showLogoutConfirmation(context);
                      },
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: _lightBlue, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: _textLight,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: _textWhite,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: _accentBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: _textWhite, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: _textWhite,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Konfirmasi Keluar",
          style: GoogleFonts.poppins(
            color: _textWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          "Apakah Anda yakin ingin keluar dari akun?",
          style: GoogleFonts.poppins(
            color: _textLight,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Batal",
              style: GoogleFonts.poppins(
                color: _lightBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              // Tambahkan fungsi logout
              Navigator.pop(context);
            },
            child: Text(
              "Keluar",
              style: GoogleFonts.poppins(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Warna tema yang konsisten dengan halaman lain
  static const Color _primaryBlue = Color(0xFF1E3A8A);
  static const Color _darkBlue = Color(0xFF172554);
  static const Color _accentBlue = Color(0xFF4A6FA5);
  static const Color _lightBlue = Color(0xFF7BA7D9);
  static const Color _cardBackground = Color(0xFF222837);
  static const Color _textWhite = Color(0xFFFFFFFF);
  static const Color _textLight = Color(0xFFB0BEC5);
}

// Halaman Edit Profil
class EditProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final String phone;
  final String location;
  final String department;
  final String about;
  final Function({
    required String name,
    required String email,
    required String phone,
    required String location,
    required String department,
    required String about,
  }) onSave;

  const EditProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.location,
    required this.department,
    required this.about,
    required this.onSave,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _departmentController;
  late TextEditingController _aboutController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phone);
    _locationController = TextEditingController(text: widget.location);
    _departmentController = TextEditingController(text: widget.department);
    _aboutController = TextEditingController(text: widget.about);
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: _textWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Edit Profil",
          style: GoogleFonts.poppins(
            color: _textWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: Text(
              "Simpan",
              style: GoogleFonts.poppins(
                color: _textWhite,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_primaryBlue, _darkBlue],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                
                // Profile Avatar
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _lightBlue, width: 3),
                  ),
                  child: Stack(
                    children: [
                      const CircleAvatar(
                        radius: 60,
                        backgroundColor: _cardBackground,
                        child: Icon(Icons.person, size: 70, color: _textLight),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: _accentBlue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: _textWhite,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Form Fields
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField("Nama", _nameController),
                      const SizedBox(height: 16),
                      _buildTextField("Email", _emailController),
                      const SizedBox(height: 16),
                      _buildTextField("Telepon", _phoneController),
                      const SizedBox(height: 16),
                      _buildTextField("Lokasi", _locationController),
                      const SizedBox(height: 16),
                      _buildTextField("Departemen", _departmentController),
                      const SizedBox(height: 16),
                      _buildTextField("Tentang", _aboutController, maxLines: 3),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentBlue,
                      foregroundColor: _textWhite,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "Simpan Perubahan",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: _textWhite,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: _darkBlue.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _accentBlue.withOpacity(0.3)),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: GoogleFonts.poppins(color: _textWhite),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _saveProfile() {
    // Simpan perubahan profil
    widget.onSave(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      location: _locationController.text,
      department: _departmentController.text,
      about: _aboutController.text,
    );
    
    // Tampilkan pesan sukses
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Profil berhasil diperbarui",
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.green,
      ),
    );
    
    // Kembali ke halaman profil
    Navigator.pop(context);
  }

  // Warna tema yang konsisten dengan halaman lain
  static const Color _primaryBlue = Color(0xFF1E3A8A);
  static const Color _darkBlue = Color(0xFF172554);
  static const Color _accentBlue = Color(0xFF4A6FA5);
  static const Color _lightBlue = Color(0xFF7BA7D9);
  static const Color _cardBackground = Color(0xFF222837);
  static const Color _textWhite = Color(0xFFFFFFFF);
  static const Color _textLight = Color(0xFFB0BEC5);
}