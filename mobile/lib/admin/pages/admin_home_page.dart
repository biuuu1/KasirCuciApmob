// Navigasi Utama Admin: Dashboard, Layanan, Kasir & Kurir, Pengaturan (konversi dari AdminApp.jsx).
import 'package:flutter/material.dart';
import '../admin_auth.dart';
import '../admin_store.dart';
import 'admin_dashboard_page.dart';
import 'settings_page.dart';
import 'tabs/service_tab.dart';
import 'tabs/staff_tab.dart';

class AdminHomePage extends StatefulWidget {
  final AdminAuth auth;
  final AdminStore store;
  final VoidCallback onLogout;

  const AdminHomePage({
    super.key,
    required this.auth,
    required this.store,
    required this.onLogout,
  });

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          const ['Dashboard Admin', 'Kelola Layanan', 'Kasir & Kurir', 'Pengaturan Toko'][_tab],
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await widget.auth.logout();
              widget.onLogout();
            },
            icon: const Icon(Icons.logout, size: 18, color: Colors.red),
            label: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          const AdminDashboardPage(),
          const ServiceTab(),
          StaffTab(store: widget.store),
          SettingsPage(store: widget.store),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.dry_cleaning_outlined), label: 'Layanan'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Staff'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Pengaturan'),
        ],
      ),
    );
  }
}
