import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class KelasLiterasiPage extends StatefulWidget {
  const KelasLiterasiPage({super.key});

  @override
  State<KelasLiterasiPage> createState() => _KelasLiterasiPageState();
}

class _KelasLiterasiPageState extends State<KelasLiterasiPage> {
  // Filter kategori aktif
  String _selectedCategory = 'Semua';

  // Daftar Kategori untuk Bullet Button
  final List<String> _categories = [
    'Semua',
    'Perfect Income',
    'Investasi',
    'Tips Pinjol',
  ];

  // Data Video (Sesuai yang kamu berikan)
  final List<Map<String, String>> _allVideos = [
    {
      'title': 'Cara Mengatur Gaji',
      'category': 'Perfect Income',
      'url': 'https://youtu.be/sCUghGYNGC4',
      'thumb': 'https://img.youtube.com/vi/sCUghGYNGC4/hqdefault.jpg'
    },
    {
      'title': 'Investasi Sejak Dini',
      'category': 'Investasi',
      'url': 'https://youtu.be/c9PrrJlntos',
      'thumb': 'https://img.youtube.com/vi/c9PrrJlntos/hqdefault.jpg'
    },
    {
      'title': 'Waspada Pinjol Ilegal',
      'category': 'Tips Pinjol',
      'url': 'https://youtu.be/7e4uNm69yZI',
      'thumb': 'https://img.youtube.com/vi/7e4uNm69yZI/hqdefault.jpg'
    },
  ];

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Logika Filter Video
    final List<Map<String, String>> filteredVideos = _selectedCategory == 'Semua'
        ? _allVideos
        : _allVideos.where((v) => v['category'] == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('Kelas Literasi',
            style: TextStyle(color: Color(0xFF1A233A), fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1A233A), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // 1. Baris Kategori (Bullet Button / Filter)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: _categories.map((cat) {
                bool isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (val) {
                      setState(() => _selectedCategory = cat);
                    },
                    selectedColor: const Color(0xFF1A233A),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF1A233A),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? Colors.transparent : Colors.grey.shade300,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // 2. Daftar Video (Grid/List)
          Expanded(
            child: filteredVideos.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: filteredVideos.length,
                    itemBuilder: (context, index) {
                      final video = filteredVideos[index];
                      return _buildVideoCard(video);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCard(Map<String, String> video) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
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
        onTap: () => _launchURL(video['url']!),
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: Image.network(
                video['thumb']!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5D8BF4).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      video['category']!,
                      style: const TextStyle(
                          color: Color(0xFF5D8BF4),
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    video['title']!,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A233A)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Tonton video ini untuk meningkatkan pemahaman finansialmu.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.video_library_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Video tidak ditemukan', style: TextStyle(color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}