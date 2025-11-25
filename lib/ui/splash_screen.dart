// lib/ui/splash_screen.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Animasi gelombang halus (lambat & rendah)
    _waveController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();

    // Animasi muncul tulisan & logo (sekali jalan)
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic),
    );
    _fadeController.forward();

    // Pindah ke Home setelah 5 detik
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const HomeScreen(),
            transitionDuration: const Duration(milliseconds: 1200),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // GELOMBANG RENDAH & HALUS (SUDAH DIKECILIN!)
          AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              return CustomPaint(
                size: MediaQuery.of(context).size,
                painter: LiquidWavePainter(_waveController.value),
              );
            },
          ),

          // KONTEN UTAMA — MUNCUL UTUH SEKALIGUS!
          FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo Fingerprint dengan Glow
                  Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.15),
                      border: Border.all(color: Colors.white.withOpacity(0.4), width: 8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyan.withOpacity(0.7),
                          blurRadius: 100,
                          spreadRadius: 40,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.fingerprint,
                      size: 130,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 80),

                  // TULISAN "Attendance App" MUNCUL UTUH SEKALIGUS!
                  Text(
                    "Attendance App",
                    style: GoogleFonts.poppins(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                      shadows: [
                        Shadow(
                          color: Colors.cyan.withOpacity(0.8),
                          blurRadius: 30,
                          offset: const Offset(0, 0),
                        ),
                        Shadow(
                          color: const Color(0xFF00D4FF),
                          blurRadius: 50,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Presensi Modern • Aman • Real-time",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: Colors.white70,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// GELOMBANG RENDAH & SUPER HALUS (SUDAH DIKECILIN TINGGINYA!)
class LiquidWavePainter extends CustomPainter {
  final double progress;
  LiquidWavePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF00D4FF),
          Color(0xFF1E90FF),
          Color(0xFF87CEEB),
          Color(0xFF4682B4),
        ],
        stops: [0.0, 0.4, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    final baseHeight = size.height * 0.75; // Lebih rendah dari sebelumnya

    path.moveTo(0, baseHeight);

    // GELOMBANG RENDAH BANGET → cuma 30 (dari 70)
    for (double x = 0; x <= size.width; x++) {
      final y = baseHeight +
          30 * math.sin((x / size.width) * 3.5 * math.pi + (progress * 4));
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}