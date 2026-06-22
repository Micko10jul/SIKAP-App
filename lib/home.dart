import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart'; // Pastikan intl diimport untuk format tanggal di reminder
import 'main.dart';
import 'landingpage.dart';
import 'tambah_cicilan.dart';
import 'riwayat_cicilan.dart';
import 'profile_page.dart';
import 'kelas_literasi.dart';
import 'notification_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final user = supabase.auth.currentUser;
  
  double gaji = 0;
  double totalCicilan = 0;
  List<Map<String, dynamic>> listCicilan = [];
  bool isLoading = true;
  int unreadCount = 0;

  final List<Map<String, String>> educationVideos = [
    {'title': 'Cara Mengatur Gaji', 'category': 'Perfect Income', 'url': 'https://youtu.be/sCUghGYNGC4', 'thumb': 'https://img.youtube.com/vi/sCUghGYNGC4/hqdefault.jpg'},
    {'title': 'Investasi Sejak Dini', 'category': 'Investasi', 'url': 'https://youtu.be/c9PrrJlntos', 'thumb': 'https://img.youtube.com/vi/c9PrrJlntos/hqdefault.jpg'},
    {'title': 'Waspada Pinjol Ilegal', 'category': 'Tips Pinjol', 'url': 'https://youtu.be/7e4uNm69yZI', 'thumb': 'https://img.youtube.com/vi/7e4uNm69yZI/hqdefault.jpg'},
  ];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => isLoading = true);
    try {
      final response = await supabase
          .from('cicilan')
          .select()
          .eq('user_id', user!.id)
          .eq('status', 'Aktif');

      final data = List<Map<String, dynamic>>.from(response);
      
      double calculatedTotal = 0;
      double storedGaji = 0;

      if (data.isNotEmpty) {
        storedGaji = (data[0]['gaji_tetap'] as num).toDouble();
        
        for (var item in data) {
          double pokok = (item['harga_pokok'] as num).toDouble();
          int tenor = item['tenor_bulan'] as int;
          double bungaPersen = (item['bunga_harian_persen'] as num).toDouble();
          
          double totalBunga = pokok * (bungaPersen / 100) * tenor;
          double totalBayar = pokok + totalBunga;
          calculatedTotal += (totalBayar / tenor);
        }
      } else {
        final lastData = await supabase
            .from('cicilan')
            .select('gaji_tetap')
            .eq('user_id', user!.id)
            .limit(1)
            .maybeSingle();
        if (lastData != null) {
          storedGaji = (lastData['gaji_tetap'] as num).toDouble();
        }
      }

      // Jalankan pengecekan pengingat dan hitung badge
      await _checkUnreadNotifications();

      setState(() {
        listCicilan = data;
        gaji = storedGaji;
        totalCicilan = calculatedTotal;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint('Error fetch: $e');
    }
  }

  // Logika otomatis untuk cek jatuh tempo H-3 dan update Badge
  Future<void> _checkUnreadNotifications() async {
    try {
      // 1. LOGIKA PENGINGAT OTOMATIS (Reminder)
      final tagihanBelumLunas = await supabase
          .from('pembayaran_cicilan')
          .select('*, cicilan(nama_barang, kategori)')
          .eq('user_id', user!.id)
          .eq('status', 'Belum Lunas');

      final now = DateTime.now();

      for (var t in tagihanBelumLunas) {
        DateTime jatuhTempo = DateTime.parse(t['jatuh_tempo']);
        int selisihHari = jatuhTempo.difference(now).inDays;

        // Cek jika jatuh tempo dalam rentang 0-3 hari
        if (selisihHari >= 0 && selisihHari <= 3) {
          // Validasi agar tidak spam notif yang sama berkali-kali
          final existingNotif = await supabase
              .from('notifications')
              .select()
              .eq('user_id', user!.id)
              .eq('type', 'reminder')
              .ilike('message', '%${t['cicilan']['nama_barang']}%bulan ke-${t['bulan_ke']}%')
              .limit(1);

          if ((existingNotif as List).isEmpty) {
            await supabase.from('notifications').insert({
              'user_id': user!.id,
              'title': 'Pengingat Pembayaran',
              'message': 'Cicilan ${t['cicilan']['nama_barang']} bulan ke-${t['bulan_ke']} akan jatuh tempo dalam $selisihHari hari (${DateFormat('dd MMM').format(jatuhTempo)}).',
              'category': t['cicilan']['kategori'],
              'type': 'reminder',
              'is_read': false,
            });
          }
        }
      }

      // 2. HITUNG ULANG BADGE
      final countResponse = await supabase
          .from('notifications')
          .select('id')
          .eq('user_id', user!.id)
          .eq('is_read', false);
      
      setState(() {
        unreadCount = (countResponse as List).length;
      });
    } catch (e) {
      debugPrint("Error check & create reminder: $e");
    }
  }

  Future<void> _handleLogout() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LandingPageV2()),
      );
    }
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    String fullName = user?.userMetadata?['full_name'] ?? 'Micko';
    
    double rasio = gaji > 0 ? (totalCicilan / gaji) : 0;
    String riskLevel = "Aman";
    Color riskColor = Colors.green;

    if (rasio > 0.3 && rasio <= 0.5) {
      riskLevel = "Waspada";
      riskColor = Colors.orange;
    } else if (rasio > 0.5) {
      riskLevel = "Bahaya";
      riskColor = Colors.red;
    } else if (gaji == 0) {
      riskLevel = "N/A";
      riskColor = Colors.grey;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      body: RefreshIndicator(
        onRefresh: fetchData,
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 120,
                  floating: true,
                  backgroundColor: const Color(0xFFF7F9FB),
                  elevation: 0,
                  automaticallyImplyLeading: false, 
                  flexibleSpace: FlexibleSpaceBar(
                    background: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Selamat Datang,', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                                  Text(fullName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A233A))),
                                ],
                              ),
                              Row(
                                children: [
                                  _buildCircleIcon(
                                    Icons.notifications_none_rounded, 
                                    onTap: () {
                                      Navigator.push(
                                        context, 
                                        MaterialPageRoute(builder: (context) => const NotificationPage())
                                      ).then((_) => fetchData()); 
                                    },
                                    showBadge: unreadCount > 0,
                                    badgeCount: unreadCount,
                                  ),
                                  const SizedBox(width: 12),
                                  _buildCircleIcon(Icons.person_outline_rounded, onTap: () {
                                    Navigator.push(
                                      context, 
                                      MaterialPageRoute(builder: (context) => const ProfilePage())
                                    ).then((_) => fetchData());
                                  }),
                                ],
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBalanceCard(),
                        const SizedBox(height: 24),
                        
                        const Text('Daftar Cicilan Aktif', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        
                        isLoading 
                          ? const Center(child: CircularProgressIndicator())
                          : listCicilan.isEmpty ? _buildEmptyState() : _buildCicilanList(),

                        const SizedBox(height: 24),
                        _buildRiskAnalysis(riskLevel, riskColor, rasio),

                        const SizedBox(height: 24),
                        _buildVideoSection(),
                        
                        const SizedBox(height: 120), 
                      ],
                    ),
                  ),
                ),
              ],
            ),
            _buildFloatingNavbar(),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleIcon(IconData icon, {required VoidCallback onTap, bool showBadge = false, int badgeCount = 0}) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white, 
              shape: BoxShape.circle, 
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
            ),
            child: Icon(icon, color: const Color(0xFF1A233A), size: 24),
          ),
          if (showBadge)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    double sisa = gaji - totalCicilan;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: const Color(0xFF1A233A), borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sisa Pendapatan Bersih', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          Text('Rp ${sisa.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildSmallBadge('GAJI: Rp ${gaji.toInt()}'),
              const SizedBox(width: 8),
              _buildSmallBadge('TOTAL CICILAN: Rp ${totalCicilan.toInt()}', isAlert: totalCicilan > (gaji * 0.5)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSmallBadge(String text, {bool isAlert = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: isAlert ? Colors.red.withOpacity(0.2) : Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildCicilanList() {
    return Column(
      children: listCicilan.map((item) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF5D8BF4).withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.payment, color: Color(0xFF5D8BF4)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['nama_barang'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(item['kategori'], style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                ],
              ),
            ),
            Text('Aktif', style: TextStyle(color: Colors.green.shade600, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Icon(Icons.account_balance_wallet_outlined, size: 40, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Tidak ada cicilan aktif.', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildRiskAnalysis(String level, Color color, double progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Analisis Risiko Keuangan', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Level: $level', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 15),
          LinearProgressIndicator(
            value: progress > 1 ? 1 : progress, 
            backgroundColor: Colors.grey.shade100, 
            color: color, 
            minHeight: 8, 
            borderRadius: BorderRadius.circular(10)
          ),
          const SizedBox(height: 15),
          Text(
            progress == 0 ? 'Mulai tambahkan cicilan untuk melihat analisa.' : 'Rasio cicilanmu saat ini adalah ${(progress * 100).toInt()}% dari pendapatan.',
            style: const TextStyle(fontSize: 12, color: Colors.grey)
          ),
        ],
      ),
    );
  }

  Widget _buildVideoSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Kelas Literasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const KelasLiterasiPage()),
                );
              }, 
              child: const Text('Lihat semua', style: TextStyle(color: Color(0xFF5D8BF4)))
            ),
          ],
        ),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: educationVideos.length,
            itemBuilder: (context, index) => _buildVideoCard(educationVideos[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoCard(Map<String, String> video) {
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => _launchURL(video['url']!),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.network(video['thumb']!, height: 110, width: double.infinity, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(video['category']!, style: const TextStyle(color: Color(0xFF5D8BF4), fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(video['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingNavbar() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 30),
        height: 70,
        decoration: BoxDecoration(
          color: const Color(0xFF1A233A),
          borderRadius: BorderRadius.circular(35),
          boxShadow: [BoxShadow(color: const Color(0xFF1A233A).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(icon: const Icon(Icons.home_filled, color: Colors.white), onPressed: fetchData),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TambahCicilanPage()),
                ).then((_) => fetchData()); 
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(color: Color(0xFF5D8BF4), shape: BoxShape.circle),
                child: const Icon(Icons.add, color: Colors.white, size: 28),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.description_outlined, color: Colors.white54), 
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RiwayatCicilanPage()),
                ).then((_) => fetchData());
              },
            ),
          ],
        ),
      ),
    );
  }
}