
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:lottie/lottie.dart';
import 'package:attendance_app/attend/attend_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with TickerProviderStateMixin {
  final Color gradientStart = const Color(0xFF0984E3);
  final Color gradientEnd = const Color(0xFF8E2DE2);

  late final FaceDetector _faceDetector;
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isBusy = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();

    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: true,
        enableClassification: true,
        enableLandmarks: true,
        enableTracking: true,
      ),
    );

    _initializeCamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        _showSnackBar("Kamera tidak ditemukan!", Colors.red);
        return;
      }

      final frontCamera = _cameras!.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras!.first,
      );

      _controller = CameraController(frontCamera, ResolutionPreset.high, enableAudio: false);
      await _controller!.initialize();

      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      _showSnackBar("Gagal akses kamera: $e", Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<bool> _checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnackBar("Aktifkan GPS dulu bang!", Colors.orange);
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnackBar("Izin lokasi ditolak", Colors.red);
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      _showSnackBar("Izin lokasi ditolak permanen", Colors.red);
      return false;
    }
    return true;
  }

  Future<void> _captureAndDetect() async {
    if (_isBusy || _controller == null || !_controller!.value.isInitialized) return;

    if (!await _checkLocationPermission()) return;

    setState(() => _isBusy = true);
    _showProcessingDialog();

    try {
      final xFile = await _controller!.takePicture();
      final inputImage = InputImage.fromFilePath(xFile.path);
      final faces = await _faceDetector.processImage(inputImage);

      if (!mounted) return;
      Navigator.pop(context); // tutup dialog

      if (faces.isNotEmpty) {
        // LANGSUNG KE ATTEND SCREEN
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => AttendScreen(image: xFile),
            transitionDuration: const Duration(milliseconds: 600),
            transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
          ),
        );
      } else {
        _showSnackBar("Wajah ga ketemu! Coba lagi", Colors.orange);
        setState(() => _isBusy = false);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showSnackBar("Error: $e", Colors.red);
        setState(() => _isBusy = false);
      }
    }
  }

  // DIALOG LOADING — PAKAI face_id_ring.json YANG SUDAH PASTI ADA!
  void _showProcessingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 20)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset("assets/raw/face_id_ring.json", width: 140, height: 140),
              const SizedBox(height: 20),
              const Text(
                "Memindai wajah...",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0984E3)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Camera Preview
          if (_isInitialized && _controller != null)
            SizedBox(width: size.width, height: size.height, child: CameraPreview(_controller!))
          else
            Container(color: Colors.black, child: const Center(child: CircularProgressIndicator(color: Colors.white))),

          // Gradient Overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black54, Colors.transparent, Colors.transparent, Colors.black87],
                stops: [0.0, 0.25, 0.75, 1.0],
              ),
            ),
          ),

          // Face Guide + Lottie Ring
          Center(
            child: SizedBox(
              width: size.width * 0.75,
              height: size.width * 0.75,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.4), width: 3),
                      boxShadow: [BoxShadow(color: Colors.white.withOpacity(0.2), blurRadius: 30, spreadRadius: 10)],
                    ),
                  ),
                  Lottie.asset("assets/raw/face_id_ring.json", fit: BoxFit.contain, repeat: true),
                ],
              ),
            ),
          ),

          // Teks Petunjuk
          const Positioned(
            top: 100,
            left: 32,
            right: 32,
            child: Column(
              children: [
                Text(
                  "Arahkan wajah ke dalam lingkaran",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  "Pastikan cahaya cukup & wajah terlihat jelas",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // Tombol Shutter
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: GestureDetector(
                onTap: _isBusy ? null : _captureAndDetect,
                child: Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [gradientStart, gradientEnd]),
                    border: Border.all(color: Colors.white, width: 5),
                    boxShadow: [
                      BoxShadow(color: gradientEnd.withOpacity(0.7), blurRadius: 30),
                    ],
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 42),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}