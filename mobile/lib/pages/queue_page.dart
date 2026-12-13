// Halaman Antrean Cucian FIFO (konversi dari frontend/src/pages/Queue.jsx).
import 'package:flutter/material.dart';
import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';
import '../services/api_service.dart';

class QueuePage extends StatefulWidget {
  final AppContext app;

  const QueuePage({super.key, required this.app});

  @override
  State<QueuePage> createState() => _QueuePageState();
}

class _QueuePageState extends State<QueuePage> {
  String _filter = 'semua';
  String? _busyId;

  Future<void> _advanceStatus(Map<String, dynamic> o, String next) async {
    final id = o['id'].toString();
    setState(() => _busyId = id);
    try {
      await widget.app.updateStatus(id, next);
      if (mounted) showAdminToast(context, 'Status diubah ke ${next.toUpperCase()}');
    } catch (e) {
      if (mounted) showAdminToast(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _markPaid(Map<String, dynamic> o) async {
    final id = o['id'].toString();
    setState(() => _busyId = id);
    try {
      await ApiService.updateOrderStatus(id, (o['status'] ?? 'antrean').toString(), paymentStatus: 'lunas');
      await widget.app.refreshOrders();
      if (mounted) showAdminToast(context, 'Pesanan ditandai LUNAS.');
    } catch (e) {
      if (mounted) showAdminToast(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.app.isLoggedIn) {
      return const Center(child: Text('Silakan login kasir untuk melihat antrean.'));
    }

    final active = widget.app.orders.where((o) {
      final st = (o['status'] ?? 'antrean').toString();
      if (st == 'diambil' || st == 'diantar' || st == 'batal') return false;
      if (_filter != 'semua' && st != _filter) return false;
      return true;
    }).toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: ['semua', 'antrean', 'proses', 'selesai'].map((f) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f.toUpperCase(), style: const TextStyle(fontSize: 11.5)),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: active.isEmpty
              ? const Center(child: Text('Belum ada antrean cucian aktif.'))
              : RefreshIndicator(
                  onRefresh: widget.app.refreshOrders,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: active.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final o = active[i] as Map<String, dynamic>;
                      final id = o['id'].toString();
                      final status = (o['status'] ?? 'antrean').toString();
                      final next = status == 'antrean'
                          ? 'proses'
                          : status == 'proses'
                              ? 'selesai'
                              : (o['delivery_type'] == 'antar_jemput' ? 'diantar' : 'diambil');
                      final busy = _busyId == id;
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
                            Text(
                              'Total: Rp ${o['total_amount'] ?? 0} • ${o['payment_status'] == 'lunas' ? 'LUNAS' : 'BELUM LUNAS'}',
                              style: const TextStyle(fontSize: 12.5, color: AdminColors.slate500),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (o['payment_status'] != 'lunas')
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: OutlinedButton(
                                      onPressed: busy ? null : () => _markPaid(o),
                                      child: const Text('Tandai Lunas'),
                                    ),
                                  ),
                                ElevatedButton(
                                  onPressed: busy ? null : () => _advanceStatus(o, next),
                                  style: ElevatedButton.styleFrom(backgroundColor: AdminColors.indigo, foregroundColor: Colors.white),
                                  child: Text(busy ? 'Memproses...' : 'Lanjut ke ${next.toUpperCase()}'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
