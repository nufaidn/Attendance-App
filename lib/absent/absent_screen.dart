// lib/absent/absent_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../ui/home_screen.dart';

class AbsentScreen extends StatefulWidget {
  const AbsentScreen({super.key});
  @override State<AbsentScreen> createState() => _AbsentScreenState();
}

class _AbsentScreenState extends State<AbsentScreen> {
  final List<String> categories = ["Sakit", "Izin", "Lainnya"];
  final nameCtrl = TextEditingController();
  final fromCtrl = TextEditingController();
  final toCtrl = TextEditingController();
  final reasonCtrl = TextEditingController();
  String selectedCategory = "Sakit";

  bool _isSubmitting = false;

  // --- Palet Warna Konsisten dengan Home Screen ---
  static const Color _primaryBlue = Color(0xFF4A6FA5);
  static const Color _accentBlue = Color(0xFF7BA7D9);
  static const Color _lightBlue = Color(0xFFE8F0FE);
  static const Color _darkBackground = Color(0xFF1A1D29);
  static const Color _cardBackground = Color(0xFF222837);
  static const Color _textWhite = Color(0xFFFFFFFF);
  static const Color _textLight = Color(0xFFB0BEC5);
  static const Color _errorColor = Color(0xFFE57373);

  final CollectionReference col = FirebaseFirestore.instance.collection('attendance');

  @override
  void dispose() {
    nameCtrl.dispose();
    fromCtrl.dispose();
    toCtrl.dispose();
    reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAbsence() async {
    if (nameCtrl.text.isEmpty || fromCtrl.text.isEmpty || toCtrl.text.isEmpty || reasonCtrl.text.isEmpty) {
      _showErrorSnackBar("Harap lengkapi semua data!");
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await col.add({
        'name': nameCtrl.text,
        'category': selectedCategory,
        'reason': reasonCtrl.text,
        'date_range': '${fromCtrl.text} - ${toCtrl.text}',
        'status': 'Pending',
        'created_at': FieldValue.serverTimestamp(),
      });

      _showSuccessDialog();

      // Clear the form fields after successful submission
      nameCtrl.clear();
      fromCtrl.clear();
      toCtrl.clear();
      reasonCtrl.clear();
      setState(() {
        selectedCategory = "Sakit";
      });
    } catch (e) {
      _showErrorSnackBar("Terjadi kesalahan: $e");
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: _cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Berhasil!",
          style: GoogleFonts.poppins(
            color: _textWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          "Pengajuan izin/sakit berhasil dikirim.\nMenunggu persetujuan.",
          style: GoogleFonts.poppins(
            color: _textLight,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (_) => false,
              );
            },
            child: Text(
              "Kembali ke Home",
              style: GoogleFonts.poppins(
                color: _accentBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: _errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: _textWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Pengajuan Izin / Sakit",
          style: GoogleFonts.poppins(
            color: _textWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              _buildHeaderSection(),
              
              const SizedBox(height: 32),
              
              // Form Section
              _buildFormSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Form Pengajuan",
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: _textWhite,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Isi form berikut untuk mengajukan izin atau sakit",
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: _textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildFormSection() {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Nama Field
            _buildTextField(
              controller: nameCtrl,
              label: "Nama Lengkap",
              icon: Icons.person_outline_rounded,
              hintText: "Masukkan nama lengkap",
            ),
            
            const SizedBox(height: 20),
            
            // Kategori Field
            _buildCategoryDropdown(),
            
            const SizedBox(height: 20),
            
            // Tanggal Field
            _buildDateFields(),
            
            const SizedBox(height: 20),
            
            // Alasan Field
            _buildReasonField(),
            
            const SizedBox(height: 32),
            
            // Submit Button
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hintText,
    int maxLines = 1,
  }) {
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
            color: _darkBackground.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _primaryBlue.withOpacity(0.3)),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: GoogleFonts.poppins(color: _textWhite),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: GoogleFonts.poppins(color: _textLight),
              prefixIcon: Icon(icon, color: _accentBlue),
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

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Kategori",
          style: GoogleFonts.poppins(
            color: _textWhite,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: _darkBackground.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _primaryBlue.withOpacity(0.3)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonFormField<String>(
              value: selectedCategory,
              dropdownColor: _cardBackground,
              style: GoogleFonts.poppins(color: _textWhite),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: Icon(Icons.arrow_drop_down_rounded, color: _accentBlue),
              items: categories.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  selectedCategory = newValue!;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Periode Izin",
          style: GoogleFonts.poppins(
            color: _textWhite,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildDateField("Dari", fromCtrl)),
            const SizedBox(width: 12),
            Expanded(child: _buildDateField("Sampai", toCtrl)),
          ],
        ),
      ],
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: _textLight,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () => _selectDate(controller),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _darkBackground.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
              // MODIFIKASI: Border berubah warna jika sudah diisi
              border: Border.all(
                color: controller.text.isEmpty 
                    ? _primaryBlue.withOpacity(0.3) 
                    : _accentBlue.withOpacity(0.7),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                // MODIFIKASI: Ikon berubah warna jika sudah diisi
                Icon(
                  Icons.calendar_today_rounded, 
                  color: controller.text.isEmpty ? _accentBlue : _textWhite, 
                  size: 20
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    controller.text.isEmpty ? "Pilih tanggal" : controller.text,
                    // MODIFIKASI: Style teks berubah jika sudah diisi
                    style: GoogleFonts.poppins(
                      color: controller.text.isEmpty ? _textLight : _textWhite,
                      fontWeight: controller.text.isEmpty ? FontWeight.normal : FontWeight.w500,
                    ),
                  ),
                ),
                // MODIFIKASI: Tampilkan ikon centang jika sudah diisi
                if (controller.text.isNotEmpty)
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 18,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReasonField() {
    return _buildTextField(
      controller: reasonCtrl,
      label: "Alasan Detail",
      icon: Icons.description_rounded,
      hintText: "Jelaskan alasan izin/sakit secara detail",
      maxLines: 3,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitAbsence,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryBlue,
          foregroundColor: _textWhite,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: _isSubmitting
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: _textWhite,
                  strokeWidth: 2,
                ),
              )
            : Text(
                "Kirim Pengajuan",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  // MODIFIKASI: Menambahkan setState untuk memastikan UI ter-update saat tanggal dipilih
  Future<void> _selectDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _primaryBlue,
              onPrimary: _textWhite,
              surface: _cardBackground,
              onSurface: _textWhite,
            ),
            dialogBackgroundColor: _darkBackground,
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      // Memanggil setState untuk memicu rebuild dan memperbarui tampilan
      setState(() {
        controller.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }
}