import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart';
import 'landingpage.dart';
import 'riwayat_cicilan.dart'; // Import halaman riwayat

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final user = supabase.auth.currentUser;
  bool _isLoading = false;
  String? _avatarUrl;
  String _fullName = "Micko";

  int totalKreditAktif = 0;
  int pembayaranAntrian = 0;
  int pembayaranSelesai = 0;

  @override
  void initState() {
    super.initState();
    _getProfileData();
    _getFinansialStats();
  }

  Future<void> _getProfileData() async {
    setState(() => _isLoading = true);
    try {
      final data = await supabase.from('profiles').select().eq('id', user!.id).single();
      setState(() {
        _fullName = data['full_name'] ?? "Micko";
        _avatarUrl = data['avatar_url'];
      });
    } catch (e) {
      debugPrint("Error profile: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getFinansialStats() async {
    try {
      // Perbaikan pemanggilan count untuk SDK terbaru
      final resCicilan = await supabase
          .from('cicilan')
          .select()
          .eq('user_id', user!.id)
          .eq('status', 'Aktif')
          .count(CountOption.exact);
      
      final resBayar = await supabase
          .from('pembayaran_cicilan')
          .select('status')
          .eq('user_id', user!.id);

      final List tagihan = resBayar as List;

      setState(() {
        totalKreditAktif = resCicilan.count ?? 0;
        pembayaranAntrian = tagihan.where((t) => t['status'] == 'Belum Lunas').length;
        pembayaranSelesai = tagihan.where((t) => t['status'] == 'Lunas').length;
      });
    } catch (e) {
      debugPrint("Error stats: $e");
    }
  }

  // REVISI 1: Pop-up Edit Informasi Pribadi
  void _showEditProfileDialog() {
    final controller = TextEditingController(text: _fullName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Edit Nama Lengkap", style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: "Masukkan nama baru",
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              await supabase.from('profiles').update({'full_name': controller.text}).eq('id', user!.id);
              setState(() => _fullName = controller.text);
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A233A), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadAvatar() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (image == null) return;

    setState(() => _isLoading = true);
    try {
      final imageFile = File(image.path);
      final fileName = '${user!.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.png';
      await supabase.storage.from('avatars').upload(fileName, imageFile, fileOptions: const FileOptions(upsert: true));
      final String publicUrl = supabase.storage.from('avatars').getPublicUrl(fileName);
      await supabase.from('profiles').update({'avatar_url': publicUrl}).eq('id', user!.id);
      setState(() => _avatarUrl = publicUrl);
    } catch (e) {
      debugPrint("Upload error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1A233A), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 55,
                            backgroundColor: Colors.white,
                            backgroundImage: _avatarUrl != null ? NetworkImage(_avatarUrl!) : null,
                            child: _avatarUrl == null ? const Icon(Icons.person, size: 50, color: Color(0xFF5D8BF4)) : null,
                          ),
                          Positioned(bottom: 0, right: 0, child: GestureDetector(
                            onTap: _uploadAvatar,
                            child: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Color(0xFF5D8BF4), shape: BoxShape.circle), child: const Icon(Icons.camera_alt, color: Colors.white, size: 18)),
                          )),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(_fullName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A233A))),
                      Text(user?.email ?? "-", style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatItem("Aktif", totalKreditAktif.toString(), Colors.blue),
                      _buildStatItem("Antrian", pembayaranAntrian.toString(), Colors.orange),
                      _buildStatItem("Selesai", pembayaranSelesai.toString(), Colors.green),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // REVISI: Menu Items
                _buildMenuTile(Icons.person_outline, "Informasi Pribadi", _showEditProfileDialog),
                
                // REVISI 3: Riwayat Aktivitas mengarah ke RiwayatCicilanPage
                _buildMenuTile(Icons.history_toggle_off_rounded, "Riwayat Aktivitas", () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const RiwayatCicilanPage()));
                }),
                
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                _buildMenuTile(Icons.logout, "Keluar Aplikasi", () async {
                  await supabase.auth.signOut();
                  if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LandingPageV2()), (route) => false);
                }, isRed: true),
              ],
            ),
          ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap, {bool isRed = false}) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: isRed ? Colors.red.withOpacity(0.1) : const Color(0xFFF7F9FB), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: isRed ? Colors.red : const Color(0xFF1A233A), size: 20),
      ),
      title: Text(title, style: TextStyle(color: isRed ? Colors.red : const Color(0xFF1A233A), fontWeight: FontWeight.w600, fontSize: 15)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
    );
  }
}