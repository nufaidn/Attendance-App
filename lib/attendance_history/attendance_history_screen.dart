// lib/attendance_history/attendance_history_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:ui';

class AttendanceHistoryScreen extends StatelessWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: const BackButton(color: Colors.white)),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF1E3A8A), Color(0xFF172554)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Text("Riwayat Absensi", style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 30),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('attendance').orderBy('created_at', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.white));
                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) return const Center(child: Text("Belum ada data", style: TextStyle(color: Colors.white70)));
                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: docs.length,
                      itemBuilder: (_, i) {
                        final data = docs[i].data() as Map<String, dynamic>;
                        final docId = docs[i].id;
                        final name = data['name'] ?? 'Unknown';
                        
                        // Perbaikan: Menggunakan field 'category' bukan 'description'
                        final category = data['category'] ?? 'Hadir';
                        final time = data['created_at'] != null ? DateFormat('dd MMM yyyy • HH:mm').format((data['created_at'] as Timestamp).toDate()) : '-';
                        
                        // Mengambil informasi tambahan
                        final reason = data['reason'] ?? 'Tidak ada alasan';
                        final status = data['status'] ?? 'Menunggu Persetujuan';
                        final dateRange = data['date_range'] ?? '-';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(radius: 28, backgroundColor: Colors.white24, child: Text(name[0].toUpperCase(), style: const TextStyle(fontSize: 24, color: Colors.white))),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(name, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                                          // Perbaikan: Menggunakan variabel 'category' yang sudah benar
                                          Text(category, style: TextStyle(color: _getCategoryColor(category), fontWeight: FontWeight.bold)),
                                          Text(time, style: const TextStyle(color: Colors.white60)),
                                        ],
                                      ),
                                    ),
                                    // Tambahkan tombol detail dan hapus
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Tombol detail
                                        IconButton(
                                          icon: const Icon(Icons.info_outline, color: Colors.white70),
                                          onPressed: () {
                                            _showDetailDialog(context, name, category, time, reason, status, dateRange);
                                          },
                                        ),
                                        // Tombol hapus
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                          onPressed: () {
                                            _showDeleteConfirmationDialog(context, docId);
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Fungsi untuk mendapatkan warna berdasarkan kategori
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Sakit':
        return Colors.redAccent;
      case 'Izin':
        return Colors.orangeAccent;
      case 'Lainnya':
        return Colors.blueAccent;
      default:
        return Colors.greenAccent; // Warna untuk 'Hadir'
    }
  }

  // Tampilkan dialog detail
  void _showDetailDialog(BuildContext context, String name, String category, String time, String reason, String status, String dateRange) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A237E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Detail Perizinan", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                _buildDetailRow("Nama", name),
                const SizedBox(height: 8),
                _buildDetailRow("Jenis", category),
                const SizedBox(height: 8),
                _buildDetailRow("Periode", dateRange),
                const SizedBox(height: 8),
                _buildDetailRow("Waktu Pengajuan", time),
                const SizedBox(height: 8),
                _buildDetailRow("Alasan", reason),
                const SizedBox(height: 8),
                _buildDetailRow("Status", status, isStatus: true),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Tutup", style: GoogleFonts.poppins(color: Colors.white)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Helper untuk membangun baris detail
  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            "$label:",
            style: GoogleFonts.poppins(color: Colors.white70, fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              color: isStatus ? _getStatusColor(value) : Colors.white,
              fontWeight: isStatus ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  // Fungsi untuk mendapatkan warna status
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange; // Untuk 'Pending'
    }
  }

  // Tampilkan dialog konfirmasi hapus
  void _showDeleteConfirmationDialog(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A237E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Konfirmasi Hapus", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
          content: Text("Apakah Anda yakin ingin menghapus riwayat ini?", style: GoogleFonts.poppins(color: Colors.white70)),
          actions: <Widget>[
            TextButton(
              child: Text("Batal", style: GoogleFonts.poppins(color: Colors.white70)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Hapus", style: GoogleFonts.poppins(color: Colors.red)),
              onPressed: () {
                // Hapus dokumen dari Firestore
                FirebaseFirestore.instance.collection('attendance').doc(docId).delete();
                Navigator.of(context).pop();
                
                // Tampilkan pesan sukses
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Riwayat berhasil dihapus", style: GoogleFonts.poppins()),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}