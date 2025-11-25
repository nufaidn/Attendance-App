import 'dart:io';
import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:attendance_app/attend/camera_screen.dart'; 
import 'package:attendance_app/ui/home_screen.dart';

class AttendScreen extends StatefulWidget {
  final XFile? image;
  const AttendScreen({super.key, this.image});

  @override
  State<AttendScreen> createState() => _AttendScreenState();
}

class _AttendScreenState extends State<AttendScreen> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  XFile? image;
  String strAlamat = "", strTime = "", strDateTime = "", strStatus = "Attend";
  bool isLoading = false;
  double dLat = 0.0, dLong = 0.0;
  final controllerName = TextEditingController();

  // Modern Blue Color Palette
  static const Color _primaryBlue = Color(0xFF4A6FA5);
  static const Color _accentBlue = Color(0xFF7BA7D9);
  static const Color _lightBlue = Color(0xFFE8F0FE);
  static const Color _darkBackground = Color(0xFF1A1D29);
  static const Color _cardBackground = Color(0xFF222837);
  static const Color _textWhite = Color(0xFFFFFFFF);
  static const Color _textLight = Color(0xFFB0BEC5);
  static const Color _successColor = Color(0xFF81C784);
  static const Color _warningColor = Color(0xFFFFB74D);

  @override
  void initState() {
    super.initState();
    image = widget.image;
    _slideController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 800)
    )..forward();
    _fadeController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 600)
    )..forward();

    handleLocationPermission();
    setDateTime();
    setStatusAbsen();

    if (image != null) {
      isLoading = true;
      getGeoLocationPosition();
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    controllerName.dispose();
    super.dispose();
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Pagi";
    if (hour < 15) return "Siang";
    if (hour < 18) return "Sore";
    return "Malam";
  }

  void setDateTime() {
    final now = DateTime.now();
    setState(() {
      strTime = DateFormat('HH:mm:ss').format(now);
      strDateTime = DateFormat('dd MMMM yyyy | HH:mm', 'id_ID').format(now);
    });
  }

  void setStatusAbsen() {
    final hour = DateTime.now().hour;
    final minute = DateTime.now().minute;
    setState(() {
      strStatus = (hour < 8 || (hour == 8 && minute <= 30)) ? "Attend" : "Late";
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool canSubmit = image != null && 
        controllerName.text.trim().isNotEmpty && 
        !isLoading && 
        strAlamat.isNotEmpty;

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
          "Check-In",
          style: TextStyle(
            color: _textWhite,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderSection(),
              const SizedBox(height: 32),
              _buildFormSection(canSubmit),
              const SizedBox(height: 32),
              _buildSubmitButton(canSubmit),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return FadeTransition(
      opacity: _fadeController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _slideController,
          curve: Curves.easeOutCubic,
        )),
        child: Container(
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
                "Selamat $greeting,",
                style: TextStyle(
                  fontSize: 18,
                  color: _textLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Nufail",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: _textWhite,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strTime,
                    style: TextStyle(
                      fontSize: 16,
                      color: _textLight,
                    ),
                  ),
                  _buildStatusChip(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    final isOnTime = strStatus == "Attend";
    final color = isOnTime ? _successColor : _warningColor;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOnTime ? Icons.check_circle : Icons.access_time,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 6),
          Text(
            strStatus,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection(bool canSubmit) {
    return FadeTransition(
      opacity: _fadeController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _slideController,
          curve: Curves.easeOutCubic,
        )),
        child: Container(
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
            children: [
              _buildPhotoSection(),
              const SizedBox(height: 24),
              _buildNameField(),
              const SizedBox(height: 24),
              _buildLocationSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Foto Selfie",
          style: TextStyle(
            color: _textWhite,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context, 
              MaterialPageRoute(builder: (_) => const CameraScreen())
            );
            if (result is XFile) {
              setState(() {
                image = result;
                isLoading = true;
              });
              getGeoLocationPosition();
            }
          },
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: _darkBackground.withOpacity(0.8),
              border: Border.all(
                color: _primaryBlue.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: image != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(
                          File(image!.path), 
                          fit: BoxFit.cover,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.6),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _primaryBlue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: _textWhite,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt_outlined,
                          size: 48,
                          color: _accentBlue.withOpacity(0.7),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Ambil Foto Selfie",
                          style: TextStyle(
                            color: _textLight,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Ketuk untuk membuka kamera",
                          style: TextStyle(
                            color: _textLight.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Nama Lengkap",
          style: TextStyle(
            color: _textWhite,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: _darkBackground.withOpacity(0.8),
            border: Border.all(color: _primaryBlue.withOpacity(0.3)),
          ),
          child: TextField(
            controller: controllerName,
            onChanged: (_) => setState(() {}),
            style: TextStyle(color: _textWhite, fontSize: 16),
            decoration: InputDecoration(
              hintText: "Masukkan nama lengkap",
              hintStyle: TextStyle(color: _textLight),
              prefixIcon: Icon(Icons.person_outline, color: _accentBlue),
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

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Lokasi Saat Ini",
          style: TextStyle(
            color: _textWhite,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: _darkBackground.withOpacity(0.8),
            border: Border.all(color: _primaryBlue.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _accentBlue,
                      ),
                    )
                  : Icon(
                      Icons.location_on_outlined,
                      color: _accentBlue,
                      size: 20,
                    ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isLoading 
                      ? "Mengambil lokasi..." 
                      : (strAlamat.isEmpty 
                          ? "Lokasi tidak tersedia" 
                          : strAlamat),
                  style: TextStyle(
                    color: isLoading ? _textLight : _textWhite,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(bool canSubmit) {
    return FadeTransition(
      opacity: _fadeController,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: canSubmit ? submitAbsen : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: canSubmit ? _primaryBlue : Colors.grey.shade700,
            foregroundColor: _textWhite,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                canSubmit ? Icons.check_circle_outline : Icons.warning_amber_rounded,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                canSubmit ? "Submit Check-In" : "Lengkapi Data Terlebih Dahulu",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Existing logic functions remain the same...
  Future<void> submitAbsen() async {
    showDialog(
      context: context, 
      barrierDismissible: false, 
      builder: (_) => Center(
        child: CircularProgressIndicator(color: _primaryBlue)
      )
    );
    try {
      await FirebaseFirestore.instance.collection('attendance').add({
        'name': controllerName.text.trim(),
        'address': strAlamat,
        'status': strStatus,
        'datetime': strDateTime,
        'image_path': image!.path,
        'latitude': dLat,
        'longitude': dLong,
        'created_at': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Check-in berhasil!"), 
          backgroundColor: Colors.green
        )
      );
      Navigator.pushAndRemoveUntil(
        context, 
        MaterialPageRoute(builder: (_) => const HomeScreen()), 
        (route) => false
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal: $e"), 
          backgroundColor: Colors.red
        )
      );
    }
  }

  Future<void> getGeoLocationPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );
      final placemarks = await placemarkFromCoordinates(
        position.latitude, 
        position.longitude
      );
      final place = placemarks[0];
      setState(() {
        dLat = position.latitude;
        dLong = position.longitude;
        strAlamat = "${place.street}, ${place.subLocality}, ${place.locality}, ${place.country}";
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal mengambil lokasi: $e"), 
            backgroundColor: Colors.red
          )
        );
      }
    }
  }

  Future<bool> handleLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Aktifkan GPS di pengaturan"))
        );
      }
      return false;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Izin lokasi ditolak permanen"))
        );
      }
      return false;
    }
    return true;
  }
}