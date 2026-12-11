// Halaman Utama Pengaturan Admin (konversi dari frontend/src/admin/pages/Settings.jsx).
import 'package:flutter/material.dart';
import '../admin_store.dart';
import '../components/admin_receipt.dart';
import '../components/admin_shell.dart';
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
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 0, label: Text('Toko')),
                          ButtonSegment(value: 1, label: Text('Chat & Nota')),
                          ButtonSegment(value: 2, label: Text('Transaksi')),
                        ],
                        selected: {_tabIndex},
                        onSelectionChanged: (s) => setState(() => _tabIndex = s.first),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (_tabIndex == 0) StoreTab(store: widget.store),
                          if (_tabIndex == 1) ChatTab(store: widget.store),
                          if (_tabIndex == 2) TransTab(store: widget.store),
                          const SizedBox(height: 16),
                          AdminReceiptPreview(store: widget.store),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
