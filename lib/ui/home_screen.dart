// lib/ui/home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../attend/attend_screen.dart';
import '../absent/absent_screen.dart';
import '../attendance_history/attendance_history_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeAnimController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // --- Palet Warna Biru Kalem yang Modern ---
  static const Color _primaryBlue = Color(0xFF4A6FA5);
  static const Color _accentBlue = Color(0xFF7BA7D9);
  // Removed unused _lightBlue field
  static const Color _darkBackground = Color(0xFF1A1D29);
  static const Color _cardBackground = Color(0xFF222837);
  static const Color _textWhite = Color(0xFFFFFFFF);
  static const Color _textLight = Color(0xFFB0BEC5);

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Selamat Pagi";
    if (hour < 15) return "Selamat Siang";
    if (hour < 18) return "Selamat Sore";
    return "Selamat Malam";
  }

  String _getToday() => DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _fadeAnimController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 1000)
    )..forward();
    
    _pulseController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 2000)
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut)
    );
  }

  @override
  void dispose() {
    _fadeAnimController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER SECTION
            _buildHeaderSection(),
            
            const SizedBox(height: 24),
            
            // MENU GRID SECTION
            _buildMenuGridSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting dengan animasi pulse yang halus
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (_, child) => Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: _primaryBlue.withAlpha((0.15 * 255).toInt()),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _primaryBlue.withAlpha((0.3 * 255).toInt())),
                ),
                child: Text(
                  _getGreeting(),
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: _textWhite,
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Nama User
          Text(
            "Nufail",
            style: GoogleFonts.poppins(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: _textWhite,
            ),
          ),
          
          const SizedBox(height: 4),
          
          // Tanggal
          Text(
            _getToday(),
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: _textLight,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Avatar Profile
          Center(
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [_primaryBlue, _accentBlue],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _primaryBlue.withAlpha((0.3 * 255).toInt()),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const CircleAvatar(
                radius: 48,
                backgroundColor: _cardBackground,
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: _accentBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGridSection() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Menu Utama",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _textWhite,
              ),
            ),
            
            const SizedBox(height: 16),
            
            Expanded(
              child: AnimatedBuilder(
                animation: _fadeAnimController,
                builder: (_, child) => FadeTransition(
                  opacity: _fadeAnimController,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: _fadeAnimController,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    child: child,
                  ),
                ),
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.9,
                  children: [
                    _buildMenuCard(
                      title: "Check-In",
                      icon: Icons.fingerprint,
                      color: _primaryBlue,
                      onTap: () => _navigateToScreen(const AttendScreen()),
                    ),
                    _buildMenuCard(
                      title: "Izin / Sakit",
                      icon: Icons.assignment_late,
                      color: Color(0xFFE57373),
                      onTap: () => _navigateToScreen(const AbsentScreen()),
                    ),
                    _buildMenuCard(
                      title: "Riwayat",
                      icon: Icons.history_rounded,
                      color: Color(0xFF81C784),
                      onTap: () => _navigateToScreen(const AttendanceHistoryScreen()),
                    ),
                    _buildMenuCard(
                      title: "Profil",
                      icon: Icons.person_outline,
                      color: Color(0xFF64B5F6),
                      onTap: () => _navigateToScreen(ProfileScreen()),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: color.withAlpha((0.2 * 255).toInt()),
        highlightColor: color.withAlpha((0.1 * 255).toInt()),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: _cardBackground,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((0.2 * 255).toInt()),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon Container
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withAlpha((0.1 * 255).toInt()),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withAlpha((0.3 * 255).toInt()),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: color,
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Title
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: _textWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToScreen(Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => screen,
        transitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (_, animation, __, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;

          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
      ),
    );
  }

  // Removed unused _showComingSoonSnackBar method
}