// Navigasi Utama Admin: Dashboard, Layanan, Kasir & Kurir, Pengaturan (konversi dari AdminApp.jsx).
import 'package:flutter/material.dart';
import '../admin_auth.dart';
import '../admin_store.dart';
import '../components/admin_ui.dart';
import 'admin_dashboard_page.dart';
import 'settings_page.dart';
import 'tabs/service_tab.dart';
import 'tabs/staff_tab.dart';

class AdminHomePage extends StatefulWidget {
  final AdminAuth auth;
  final AdminStore store;
  final VoidCallback onLogout;
  final VoidCallback onBack;
  final VoidCallback onGoLogin;

  const AdminHomePage({
    super.key,
    required this.auth,
    required this.store,
    required this.onLogout,
    required this.onBack,
    required this.onGoLogin,
  });

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.auth,
      builder: (context, _) {
        final loggedIn = widget.auth.isLoggedIn;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Kembali ke Landing',
              onPressed: widget.onBack,
            ),
            title: Text(
              const ['Dashboard Admin', 'Kelola Layanan', 'Kasir & Kurir', 'Pengaturan Toko'][_tab],
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            actions: [
              if (loggedIn)
                TextButton.icon(
                  onPressed: () async {
                    await widget.auth.logout();
                    widget.onLogout();
                  },
                  icon: const Icon(Icons.logout, size: 18, color: Colors.red),
                  label: const Text('Keluar', style: TextStyle(color: Colors.red)),
                )
              else
                TextButton.icon(
                  onPressed: widget.onGoLogin,
                  icon: const Icon(Icons.login, size: 18),
                  label: const Text('Masuk'),
                ),
            ],
          ),
          body: Column(
            children: [
              if (!loggedIn)
                Container(
                  width: double.infinity,
                  color: AdminColors.indigoSoft,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: const Text(
                    'Mode pratinjau Admin: Silakan Masuk untuk memuat & menyimpan data toko.',
                    style: TextStyle(fontSize: 12, color: AdminColors.indigo, fontWeight: FontWeight.w500),
                  ),
                ),
              Expanded(
                child: IndexedStack(
                  index: _tab,
                  children: [
                    const AdminDashboardPage(),
                    const ServiceTab(),
                    StaffTab(store: widget.store),
                    SettingsPage(store: widget.store),
                  ],
                ),
              ),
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
      },
    );
  }
}
