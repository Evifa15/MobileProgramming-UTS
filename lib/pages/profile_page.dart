// lib/pages/profile_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';
import 'notifications_page.dart';  

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});


  void _showFeatureComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Anda mengklik: $feature (Fitur sedang dikembangkan)')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
           
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
               
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Theme.of(context).colorScheme.primary, width: 3),
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      child: Icon(Icons.person, size: 50, color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                  const SizedBox(height: 15),
                
                  const Text(
                    'Evi Fauziah', 
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'evifa15@gmail.com', 
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

           
            _buildSectionTitle(context, 'Pengaturan Umum'),
            const SizedBox(height: 10),
            
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  
                  SwitchListTile(
                    title: const Text('Mode Gelap'),
                    secondary: Icon(Icons.dark_mode_rounded, color: Colors.purple.shade300),
                    value: isDarkMode,
                    onChanged: (val) {
                      ref.read(themeProvider.notifier).toggleTheme(val);
                    },
                  ),
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Keamanan Akun'),
                    leading: const Icon(Icons.lock_outline_rounded, color: Colors.blue),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showFeatureComingSoon(context, 'Keamanan Akun'), // <--- Sudah Clickable
                  ),
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Notifikasi'),
                    leading: const Icon(Icons.notifications_active_outlined, color: Colors.orange),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsPage()));
                    }, 
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

          
            _buildSectionTitle(context, 'Lainnya'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                ],
              ),
              child: Column(
                children: [
                  
                  ListTile(
                    title: const Text('Bantuan & Support'),
                    leading: const Icon(Icons.headset_mic_outlined, color: Colors.green),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showFeatureComingSoon(context, 'Bantuan & Support'), // <--- Sudah Clickable
                  ),
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Tentang Aplikasi'),
                    leading: const Icon(Icons.info_outline, color: Colors.grey),
                    trailing: const Text('v1.0.0', style: TextStyle(color: Colors.grey)),
                    onTap: () => _showFeatureComingSoon(context, 'Tentang Aplikasi'), // <--- Sudah Clickable
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => _showFeatureComingSoon(context, 'Keluar Akun'), // <--- Sudah Clickable
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Keluar Akun', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 5),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14, 
          fontWeight: FontWeight.bold, 
          color: Theme.of(context).colorScheme.primary
        ),
      ),
    );
  }
}