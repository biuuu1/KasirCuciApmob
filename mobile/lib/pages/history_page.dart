// Halaman Riwayat Transaksi (konversi dari frontend/src/pages/History.jsx).
import 'package:flutter/material.dart';
import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';

class HistoryPage extends StatefulWidget {
  final AppContext app;

  const HistoryPage({super.key, required this.app});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    if (!widget.app.isLoggedIn) {
      return const Center(child: Text('Silakan login kasir untuk melihat riwayat.'));
    }
    final list = widget.app.orders.where((o) {
      final inv = (o['invoice_number'] ?? '').toString().toLowerCase();
      final name = (o['customer_name'] ?? '').toString().toLowerCase();
      return inv.contains(_query.toLowerCase()) || name.contains(_query.toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: adminInputDecoration('Cari No. Nota atau Nama Pelanggan').copyWith(
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('Tidak ada transaksi ditemukan.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final o = list[i] as Map<String, dynamic>;
                    return AdminCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text((o['invoice_number'] ?? '#').toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${o['customer_name'] ?? '-'} • ${o['status'] ?? '-'}'),
                        trailing: Text('Rp ${o['total_amount'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold, color: AdminColors.indigo)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
