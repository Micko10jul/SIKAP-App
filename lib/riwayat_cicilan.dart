import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'main.dart';

class RiwayatCicilanPage extends StatefulWidget {
  const RiwayatCicilanPage({super.key});

  @override
  State<RiwayatCicilanPage> createState() => _RiwayatCicilanPageState();
}

class _RiwayatCicilanPageState extends State<RiwayatCicilanPage> {
  final user = supabase.auth.currentUser;
  List<Map<String, dynamic>> listCicilan = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRiwayat();
  }

  Future<void> fetchRiwayat() async {
    setState(() => isLoading = true);
    try {
      final response = await supabase
          .from('cicilan')
          .select()
          .eq('user_id', user!.id)
          .order('created_at', ascending: false);

      setState(() {
        listCicilan = List<Map<String, dynamic>>.from(response);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint('Error fetch riwayat: $e');
    }
  }

  void _showDetailPembayaran(Map<String, dynamic> cicilan) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _DetailPembayaranSheet(cicilan: cicilan),
    ).then((_) => fetchRiwayat());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('Riwayat Kredit', 
          style: TextStyle(color: Color(0xFF1A233A), fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1A233A), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading 
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5D8BF4)))
          : listCicilan.isEmpty 
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: listCicilan.length,
                  itemBuilder: (context, index) => _buildCicilanCard(listCicilan[index]),
                ),
    );
  }

  Widget _buildCicilanCard(Map<String, dynamic> item) {
    bool isLunas = item['status'] == 'Lunas';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: InkWell(
        onTap: () => _showDetailPembayaran(item),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF5D8BF4).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item['kategori'] == 'Kendaraan' ? Icons.directions_bike : Icons.shopping_bag_outlined,
                  color: const Color(0xFF5D8BF4),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['nama_barang'], 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('${item['tenor_bulan']} Bulan • ${item['kategori']}', 
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isLunas ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item['status'],
                  style: TextStyle(
                    color: isLunas ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Belum ada riwayat kredit', style: TextStyle(color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}

class _DetailPembayaranSheet extends StatefulWidget {
  final Map<String, dynamic> cicilan;
  const _DetailPembayaranSheet({required this.cicilan});

  @override
  State<_DetailPembayaranSheet> createState() => _DetailPembayaranSheetState();
}

class _DetailPembayaranSheetState extends State<_DetailPembayaranSheet> {
  final user = supabase.auth.currentUser;
  List<Map<String, dynamic>> tagihan = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchTagihan();
  }

  Future<void> fetchTagihan() async {
    final res = await supabase
        .from('pembayaran_cicilan')
        .select()
        .eq('cicilan_id', widget.cicilan['id'])
        .order('bulan_ke', ascending: true);
    
    setState(() {
      tagihan = List<Map<String, dynamic>>.from(res);
      loading = false;
    });
  }

  Future<void> _bayarBulan(Map<String, dynamic> data) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pelunasan'),
        content: Text('Apakah Anda sudah membayar cicilan bulan ke-${data['bulan_ke']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Belum')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Iya, Sudah')),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // 1. Update status pembayaran jadi Lunas
        await supabase.from('pembayaran_cicilan').update({
          'status': 'Lunas',
          'tanggal_bayar_asli': DateTime.now().toIso8601String(),
        }).eq('id', data['id']);

        // 2. OTOMATIS: Insert ke tabel notifications
        await supabase.from('notifications').insert({
          'user_id': user!.id,
          'title': 'Pembayaran Berhasil!',
          'message': 'Cicilan ${widget.cicilan['nama_barang']} bulan ke-${data['bulan_ke']} telah dibayar.',
          'category': widget.cicilan['kategori'],
          'type': 'payment_success',
          'is_read': false,
        });

        fetchTagihan();
        _checkFullSettlement();
      } catch (e) {
        debugPrint("Gagal bayar: $e");
      }
    }
  }

  Future<void> _checkFullSettlement() async {
    final res = await supabase
        .from('pembayaran_cicilan')
        .select('status')
        .eq('cicilan_id', widget.cicilan['id']);
    
    bool allLunas = (res as List).every((t) => t['status'] == 'Lunas');
    
    if (allLunas) {
      await supabase
          .from('cicilan')
          .update({'status': 'Lunas'})
          .eq('id', widget.cicilan['id']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Column(
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),
          Text(widget.cicilan['nama_barang'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Text('Jadwal Pembayaran Bulanan', style: TextStyle(color: Colors.grey, fontSize: 13)),
          const Divider(height: 40),
          Expanded(
            child: loading 
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: tagihan.length,
                  itemBuilder: (context, index) {
                    var t = tagihan[index];
                    bool isLunas = t['status'] == 'Lunas';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isLunas ? Colors.green.withOpacity(0.05) : Colors.grey.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isLunas ? Colors.green : Colors.grey,
                            radius: 15,
                            child: Text('${t['bulan_ke']}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Rp ${t['nominal_bayar'].toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text('Jatuh Tempo: ${DateFormat('dd MMM yyyy').format(DateTime.parse(t['jatuh_tempo']))}', 
                                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          ),
                          isLunas 
                            ? const Icon(Icons.check_circle, color: Colors.green)
                            : ElevatedButton(
                                onPressed: () => _bayarBulan(t),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1A233A),
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  minimumSize: const Size(60, 30),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('Bayar', style: TextStyle(fontSize: 11, color: Colors.white)),
                              ),
                        ],
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}