import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'main.dart';

class TambahCicilanPage extends StatefulWidget {
  const TambahCicilanPage({super.key});

  @override
  State<TambahCicilanPage> createState() => _TambahCicilanPageState();
}

class _TambahCicilanPageState extends State<TambahCicilanPage> {
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _tenorController = TextEditingController(text: '12');
  final _bungaController = TextEditingController(text: '2.0');
  final _gajiController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now(); 
  String _selectedKategori = 'Kendaraan';
  bool _isGajiLocked = false;

  final List<Map<String, dynamic>> _kategoriList = [
    {'name': 'Kendaraan', 'icon': Icons.directions_bike},
    {'name': 'Gadget', 'icon': Icons.laptop_mac},
    {'name': 'Hunian', 'icon': Icons.home_work},
    {'name': 'Usaha', 'icon': Icons.storefront},
  ];

  @override
  void initState() {
    super.initState();
    _checkExistingGaji();
  }

  Future<void> _checkExistingGaji() async {
    final res = await supabase
        .from('cicilan')
        .select('gaji_tetap')
        .eq('user_id', supabase.auth.currentUser!.id)
        .limit(1)
        .maybeSingle();

    if (res != null && res['gaji_tetap'] != null) {
      setState(() {
        _gajiController.text = (res['gaji_tetap'] as num).toInt().toString();
        _isGajiLocked = true; 
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showReceipt() {
    double pokok = double.tryParse(_hargaController.text) ?? 0;
    int tenor = int.tryParse(_tenorController.text) ?? 1;
    double bungaBulan = double.tryParse(_bungaController.text) ?? 0;

    double totalBunga = pokok * (bungaBulan / 100) * tenor;
    double totalBayar = pokok + totalBunga;
    double cicilanPerBulan = totalBayar / tenor;

    DateTime tanggalSelesai = DateTime(_selectedDate.year, _selectedDate.month + tenor, _selectedDate.day);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildReceiptSheet(cicilanPerBulan, totalBayar, totalBunga, tanggalSelesai),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Tambah Pembiayaan', style: TextStyle(color: Color(0xFF1A233A), fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1A233A), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Pilih Kategori"),
            const SizedBox(height: 16),
            _buildKategoriSlider(),
            const SizedBox(height: 32),
            
            _buildInputGroup("Gaji Bersih Perbulan", "Masukkan gaji", _gajiController, isNumber: true, enabled: !_isGajiLocked, prefix: "Rp "),
            _buildInputGroup("Nama Barang", "Contoh: Honda Vario", _namaController),
            
            _buildLabel("Tanggal Mulai Kredit"),
            const SizedBox(height: 10),
            InkWell(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('dd MMMM yyyy').format(_selectedDate), style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Icon(Icons.calendar_today, size: 18, color: Color(0xFF5D8BF4)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            _buildInputGroup("Harga Barang", "0", _hargaController, isNumber: true, prefix: "Rp "),
            
            Row(
              children: [
                Expanded(child: _buildInputGroup("Tenor (Bulan)", "12", _tenorController, isNumber: true)),
                const SizedBox(width: 16),
                Expanded(child: _buildInputGroup("Bunga (%) / Bln", "2.0", _bungaController, isNumber: true)),
              ],
            ),
            const SizedBox(height: 40),
            _buildPrimaryButton("VERIFIKASI DATA", _showReceipt),
          ],
        ),
      ),
    );
  }

  Widget _buildKategoriSlider() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _kategoriList.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedKategori == _kategoriList[index]['name'];
          return GestureDetector(
            onTap: () => setState(() => _selectedKategori = _kategoriList[index]['name']),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 85,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF5D8BF4) : Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_kategoriList[index]['icon'], color: isSelected ? Colors.white : Colors.grey),
                  const SizedBox(height: 8),
                  Text(_kategoriList[index]['name'], style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReceiptSheet(double cicilan, double total, double bunga, DateTime selesai) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),
          const Text("Estimasi Cicilan", style: TextStyle(color: Colors.grey)),
          Text("Rp ${cicilan.toInt()}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const Divider(height: 40),
          _buildRowReceipt("Mulai", DateFormat('MMM yyyy').format(_selectedDate)),
          _buildRowReceipt("Selesai", DateFormat('MMM yyyy').format(selesai)),
          _buildRowReceipt("Total Bunga", "Rp ${bunga.toInt()}"),
          const SizedBox(height: 32),
          _buildPrimaryButton("SIMPAN KREDIT", () async {
            try {
              // 1. Simpan Data Utama Cicilan & Ambil ID-nya
              final cicilanRes = await supabase.from('cicilan').insert({
                'user_id': supabase.auth.currentUser!.id,
                'nama_barang': _namaController.text,
                'kategori': _selectedKategori,
                'harga_pokok': double.parse(_hargaController.text),
                'tenor_bulan': int.parse(_tenorController.text),
                'bunga_harian_persen': double.parse(_bungaController.text), 
                'gaji_tetap': double.parse(_gajiController.text),
                'tanggal_mulai': _selectedDate.toIso8601String(),
                'tanggal_selesai': selesai.toIso8601String(),
                'status': 'Aktif',
              }).select().single();

              final String cicilanId = cicilanRes['id'];
              final int tenor = int.parse(_tenorController.text);

              // 2. Persiapkan jadwal pembayaran bulanan (Bulk Insert)
              List<Map<String, dynamic>> listTagihan = [];
              for (int i = 1; i <= tenor; i++) {
                DateTime jatuhTempo = DateTime(_selectedDate.year, _selectedDate.month + i, _selectedDate.day);
                listTagihan.add({
                  'cicilan_id': cicilanId,
                  'user_id': supabase.auth.currentUser!.id,
                  'bulan_ke': i,
                  'nominal_bayar': cicilan,
                  'jatuh_tempo': jatuhTempo.toIso8601String(),
                  'status': 'Belum Lunas',
                });
              }

              // 3. Simpan semua jadwal sekaligus
              await supabase.from('pembayaran_cicilan').insert(listTagihan);

              if (mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Kredit dan jadwal pembayaran berhasil dibuat!")),
                );
              }
            } catch (e) {
              debugPrint("Gagal menyimpan: $e");
            }
          }),
        ],
      ),
    );
  }

  Widget _buildInputGroup(String label, String hint, TextEditingController controller, {bool isNumber = false, bool enabled = true, String? prefix}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            prefixText: prefix,
            hintText: hint,
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey[200],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildLabel(String text) => Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14));

  Widget _buildRowReceipt(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))],
      ),
    );
  }

  Widget _buildPrimaryButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A233A), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
        child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}