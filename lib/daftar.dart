import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart'; // Pastikan ini mengarah ke main.dart yang berisi variabel 'supabase'

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool _isPasswordVisible = false;
  bool _isConfirmVisible = false;
  bool _isLoading = false;

  // Controllers untuk mengambil input user
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  // Fungsi Register ke Supabase
  Future<void> _handleRegister() async {
    if (_passwordController.text != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password tidak cocok!'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        data: {'full_name': _nameController.text.trim()},
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi Berhasil! Silakan cek email.'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: -50,
            right: -50,
            child: _buildAura(const Color(0xFF5D8BF4).withOpacity(0.06), 250),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    style: IconButton.styleFrom(backgroundColor: Colors.grey.withOpacity(0.05)),
                  ),
                  const SizedBox(height: 24),
                  const Text('Buat Akun Baru', 
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFF1A233A), letterSpacing: -1.0)
                  ),
                  const SizedBox(height: 32),
                  
                  _buildLabel('Nama Lengkap'),
                  const SizedBox(height: 8),
                  _buildTextField(hint: 'Nama lengkap', icon: Icons.badge_outlined, controller: _nameController),
                  
                  const SizedBox(height: 18),
                  _buildLabel('Email'),
                  const SizedBox(height: 8),
                  _buildTextField(hint: 'Email', icon: Icons.email_outlined, controller: _emailController),
                  
                  const SizedBox(height: 18),
                  _buildLabel('Password'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    hint: 'Buat password',
                    icon: Icons.lock_open_rounded,
                    controller: _passwordController,
                    isPassword: true,
                    isObscured: !_isPasswordVisible,
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                      icon: Icon(_isPasswordVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    ),
                  ),
                  
                  const SizedBox(height: 18),
                  _buildLabel('Konfirmasi Password'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    hint: 'Ulangi password',
                    icon: Icons.lock_outline_rounded,
                    controller: _confirmController,
                    isPassword: true,
                    isObscured: !_isConfirmVisible,
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _isConfirmVisible = !_isConfirmVisible),
                      icon: Icon(_isConfirmVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  _buildGradientButton(
                    text: _isLoading ? 'Memproses...' : 'Daftar Sekarang',
                    onPressed: _isLoading ? () {} : _handleRegister,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPERS (PASTIKAN ADA DI DALAM CLASS _RegisterPageState) ---

  Widget _buildAura(Color color, double size) => Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));

  Widget _buildLabel(String label) => Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A233A)));

  Widget _buildTextField({
    required String hint, 
    required IconData icon, 
    required TextEditingController controller,
    bool isPassword = false, 
    bool isObscured = false, 
    Widget? suffixIcon
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword && isObscured,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF5D8BF4), size: 20),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildGradientButton({required String text, required VoidCallback onPressed}) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [Color(0xFF1A233A), Color(0xFF2E3B5E)]),
        boxShadow: [BoxShadow(color: const Color(0xFF1A233A).withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}