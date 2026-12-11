// Halaman Utama Pengaturan Admin (konversi dari frontend/src/admin/pages/Settings.jsx).
import 'package:flutter/material.dart';
import '../admin_store.dart';
import '../components/admin_receipt.dart';
import '../components/admin_shell.dart';
import '../components/admin_ui.dart';
import 'tabs/chat_tab.dart';
import 'tabs/store_tab.dart';
import 'tabs/trans_tab.dart';

class SettingsPage extends StatefulWidget {
  final AdminStore store;

  const SettingsPage({super.key, required this.store});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.store.loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        return AdminShell(
          title: 'Pengaturan Toko',
          body: widget.store.loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AdminColors.border),
                        ),
                        child: Row(
                          children: [
                            _tabBtn(0, Icons.storefront_outlined, 'Toko'),
                            _tabBtn(1, Icons.chat_bubble_outline, 'Chat & Nota'),
                            _tabBtn(2, Icons.payments_outlined, 'Transaksi'),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final tabBody = Column(
                            children: [
                              if (_tabIndex == 0) StoreTab(store: widget.store),
                              if (_tabIndex == 1) ChatTab(store: widget.store),
                              if (_tabIndex == 2) TransTab(store: widget.store),
                            ],
                          );
                          if (c.maxWidth >= 820) {
                            return SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 3, child: tabBody),
                                  const SizedBox(width: 16),
                                  Expanded(flex: 2, child: AdminReceiptPreview(store: widget.store)),
                                ],
                              ),
                            );
                          }
                          return ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              tabBody,
                              const SizedBox(height: 16),
                              AdminReceiptPreview(store: widget.store),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _tabBtn(int idx, IconData icon, String label) {
    final active = _tabIndex == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tabIndex = idx),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AdminColors.indigoSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: active ? AdminColors.indigo : AdminColors.slate500),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AdminColors.indigo : AdminColors.slate500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
