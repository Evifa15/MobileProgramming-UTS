// lib/pages/notifications_page.dart

import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> notifications = [
      {
        'title': 'Gaji Masuk!',
        'body': 'Pemasukan sebesar Rp 8.000.000 telah tercatat.',
        'time': '2 Jam yang lalu',
        'type': 'income'
      },
      {
        'title': 'Pengingat Menabung',
        'body': 'Jangan lupa sisihkan uang untuk target "Beli Laptop".',
        'time': '5 Jam yang lalu',
        'type': 'info'
      },
      {
        'title': 'Transaksi Berhasil',
        'body': 'Pembayaran Kopi sebesar Rp 25.000 berhasil disimpan.',
        'time': '1 Hari yang lalu',
        'type': 'expense'
      },
      {
        'title': 'Update Aplikasi',
        'body': 'Fitur baru telah tersedia. Cek sekarang!',
        'time': '2 Hari yang lalu',
        'type': 'system'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
      ),
      body: notifications.isEmpty
          ? const Center(child: Text('Tidak ada notifikasi baru.'))
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return _buildNotificationItem(context, notif);
              },
            ),
    );
  }

  Widget _buildNotificationItem(BuildContext context, Map<String, String> notif) {
    IconData icon;
    Color color;

    
    switch (notif['type']) {
      case 'income':
        icon = Icons.account_balance_wallet_rounded;
        color = Colors.green;
        break;
      case 'expense':
        icon = Icons.monetization_on_outlined;
        color = Colors.red;
        break;
      case 'info':
        icon = Icons.lightbulb_outline;
        color = Colors.amber;
        break;
      default:
        icon = Icons.notifications_none;
        color = Theme.of(context).colorScheme.primary;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          notif['title']!,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            notif['body']!,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ),
        trailing: Text(
          notif['time']!,
          style: TextStyle(color: Colors.grey[400], fontSize: 10),
        ),
        onTap: () {
          
        },
      ),
    );
  }
}