import 'package:flutter/material.dart';
import 'login.dart';
import 'daftar.dart';
// Frame: Landing Page Mobile (Improved Version)
// UI Improvement: Menambahkan Mesh Gradient atau soft background aura untuk menghilangkan kesan kaku/sepi.
// UI Improvement: Menggunakan Hierarki Tipografi yang lebih dinamis (Headline & Sub-headline).
// UI Improvement: Tombol menggunakan Shadow yang lembut (Soft Shadow) agar terlihat lebih modern/elevated.
// UI Improvement: Menambahkan elemen dekoratif visual di latar belakang untuk mengisi ruang kosong.

class LandingPageV2 extends StatelessWidget {
  const LandingPageV2({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Decoration (Agar tidak sepi)
          Positioned(
            top: -size.width * 0.2,
            right: -size.width * 0.2,
            child: _buildBackgroundCircle(const Color(0xFF5D8BF4).withOpacity(0.05), size.width * 0.8),
          ),
          Positioned(
            bottom: -size.width * 0.3,
            left: -size.width * 0.3,
            child: _buildBackgroundCircle(const Color(0xFF1A233A).withOpacity(0.03), size.width * 0.9),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  
                  // Typography Improvement: Split Headline & Sub-headline
                  Column(
                    children: [
                      Text(
                        'SIKAP',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900, // Extra Bold
                          color: const Color(0xFF1A233A),
                          letterSpacing: -1.0,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5D8BF4).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Sistem informasi aman pembiayaan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF5D8BF4),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Illustration Container with subtle shadow
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.1),
                          blurRadius: 50,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/Ewallet.png',
                      height: size.height * 0.35,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.auto_graph_rounded, size: 120, color: Colors.blueGrey),
                    ),
                  ),

                  const Spacer(),

                  // Action Buttons with Modern Elevation
                  Column(
                    children: [
                      _buildEnhancedButton(
                        text: 'Masuk ke Akun',
                        isPrimary: true,
                        onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginPage()),
                            );
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildEnhancedButton(
                        text: 'Daftar Baru',
                        isPrimary: false,
                        onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const RegisterPage()),
                            );
                        },
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Footer Text
                  Text(
                    'Versi 1.0.0',
                    style: TextStyle(
                      color: Colors.grey.withOpacity(0.6),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundCircle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildEnhancedButton({
    required String text,
    required bool isPrimary,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: isPrimary 
          ? [
              BoxShadow(
                color: const Color(0xFF1A233A).withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              )
            ] 
          : null,
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? const Color(0xFF1A233A) : Colors.white,
          foregroundColor: isPrimary ? Colors.white : const Color(0xFF1A233A),
          elevation: 0,
          side: isPrimary ? null : const BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}