import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart';
import 'package:intl/intl.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final user = supabase.auth.currentUser;
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    try {
      final response = await supabase
          .from('notifications')
          .select()
          .eq('user_id', user!.id)
          .order('created_at', ascending: false);
      
      setState(() {
        _notifications = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetch notif: $e");
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', user!.id)
          .eq('is_read', false);
      
      _fetchNotifications(); // Refresh list
    } catch (e) {
      debugPrint("Error mark read: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('Notifikasi', style: TextStyle(color: Color(0xFF1A233A), fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1A233A), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: const Text('Baca Semua', style: TextStyle(color: Color(0xFF5D8BF4), fontSize: 12)),
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _notifications.isEmpty 
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notif = _notifications[index];
                return _buildNotifCard(notif);
              },
            ),
    );
  }

  Widget _buildNotifCard(Map<String, dynamic> notif) {
    bool isRead = notif['is_read'] ?? false;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isRead ? Colors.white.withOpacity(0.6) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isRead ? null : Border.all(color: const Color(0xFF5D8BF4).withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getIconColor(notif['category']).withOpacity(0.1),
              shape: BoxShape.circle
            ),
            child: Icon(_getIconData(notif['category']), color: _getIconColor(notif['category']), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(notif['title'], style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold, fontSize: 14)),
                    if (!isRead) Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF5D8BF4), shape: BoxShape.circle)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(notif['message'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 8),
                Text(
                  DateFormat('dd MMM, HH:mm').format(DateTime.parse(notif['created_at'])),
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String? category) {
    switch (category) {
      case 'Gadget': return Icons.laptop_mac;
      case 'Kendaraan': return Icons.directions_bike;
      default: return Icons.notifications_active;
    }
  }

  Color _getIconColor(String? category) {
    return category == 'Gadget' ? const Color(0xFF5D8BF4) : const Color(0xFF1A233A);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Belum ada notifikasi', style: TextStyle(color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}