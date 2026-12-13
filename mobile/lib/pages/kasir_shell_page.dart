// Shell utama Kasir dengan 4 Tab: POS, Antrean, Riwayat, Pengantaran (konversi dari App.jsx & Navbar.jsx).
import 'package:flutter/material.dart';
import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';
import 'delivery_page.dart';
import 'history_page.dart';
import 'kasir_login_modal.dart';
import 'location_confirm_page.dart';
import 'pos_page.dart';
import 'queue_page.dart';

class KasirShellPage extends StatefulWidget {
  final AppContext app;
  final VoidCallback onSwitchRole;

  const KasirShellPage({super.key, required this.app, required this.onSwitchRole});

  @override
  State<KasirShellPage> createState() => _KasirShellPageState();
}

class _KasirShellPageState extends State<KasirShellPage> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    widget.app.loadInitialData();
  }

  Future<void> _openLogin() async {
    final ok = await showDialog<bool>(context: context, builder: (_) => KasirLoginModal(app: widget.app));
    if (ok == true && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (ctx) => LocationConfirmPage(
            role: 'kasir',
            label: 'Kasir ${widget.app.session?['cashier_code'] ?? ''}',
            onContinue: () => Navigator.of(ctx).pop(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.app,
      builder: (context, _) {
        final outletName = (widget.app.outlet['name'] ?? 'KasirCuci').toString();
        return Scaffold(
          backgroundColor: AdminColors.bg,
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: AdminColors.slate900,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Kembali ke Landing',
              onPressed: widget.onSwitchRole,
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(outletName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                Text(
                  widget.app.isLoggedIn ? 'Kasir: ${widget.app.session?['name'] ?? ''}' : 'Mode Pratinjau (Belum Login)',
                  style: const TextStyle(fontSize: 11, color: AdminColors.slate500),
                ),
              ],
            ),
            actions: [
              if (widget.app.isLoggedIn)
                TextButton.icon(
                  onPressed: () async {
                    await widget.app.logout();
                    widget.onSwitchRole();
                  },
                  icon: const Icon(Icons.logout, size: 18, color: Colors.red),
                  label: const Text('Keluar', style: TextStyle(color: Colors.red)),
                )
              else
                TextButton.icon(
                  onPressed: _openLogin,
                  icon: const Icon(Icons.login, size: 18),
                  label: const Text('Masuk'),
                ),
            ],
          ),
          body: widget.app.loading
              ? const Center(child: CircularProgressIndicator())
              : IndexedStack(
                  index: _tab,
                  children: [
                    PosPage(app: widget.app),
                    QueuePage(app: widget.app),
                    HistoryPage(app: widget.app),
                    DeliveryPage(app: widget.app),
                  ],
                ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'POS'),
              NavigationDestination(icon: Icon(Icons.local_laundry_service), label: 'Antrean'),
              NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
              NavigationDestination(icon: Icon(Icons.delivery_dining), label: 'Pengantaran'),
            ],
          ),
        );
      },
    );
  }
}
