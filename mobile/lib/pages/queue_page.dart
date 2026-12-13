// Halaman Antrean Cucian FIFO (konversi dari frontend/src/pages/Queue.jsx).
import 'package:flutter/material.dart';
import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';

class QueuePage extends StatelessWidget {
  final AppContext app;

  const QueuePage({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final active = app.orders
        .where((o) => o['status'] != 'diambil' && o['status'] != 'diantar' && o['status'] != 'batal')
        .toList();
    if (!app.isLoggedIn) {
      return const Center(child: Text('Silakan login kasir untuk melihat antrean.'));
    }
    if (active.isEmpty) {
      return const Center(child: Text('Belum ada antrean cucian aktif.'));
    }
    return RefreshIndicator(
      onRefresh: app.refreshOrders,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: active.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final o = active[i] as Map<String, dynamic>;
          final status = (o['status'] ?? 'antrean').toString();
          final next = status == 'antrean'
              ? 'proses'
              : status == 'proses'
                  ? 'selesai'
                  : (o['delivery_type'] == 'antar_jemput' ? 'diantar' : 'diambil');
          return AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      (o['invoice_number'] ?? o['invoice'] ?? '#').toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AdminColors.indigo),
                    ),
                    Chip(label: Text(status.toUpperCase(), style: const TextStyle(fontSize: 11))),
                  ],
                ),
                Text((o['customer_name'] ?? '-').toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Total: Rp ${o['total_amount'] ?? 0}', style: const TextStyle(fontSize: 12.5, color: AdminColors.slate500)),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () => app.updateStatus(o['id'].toString(), next),
                    style: ElevatedButton.styleFrom(backgroundColor: AdminColors.indigo, foregroundColor: Colors.white),
                    child: Text('Lanjut ke ${next.toUpperCase()}'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
