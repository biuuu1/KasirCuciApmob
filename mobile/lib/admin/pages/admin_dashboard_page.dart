// Dashboard Ringkasan Omzet & Riwayat Transaksi Admin (konversi dari frontend/src/admin/pages/Queue.jsx).
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../components/admin_ui.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  Map<String, dynamic> _data = {};
  List<dynamic> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await Future.wait([
        ApiService.getAdminDashboard(),
        ApiService.listOrders(),
      ]);
      if (mounted) {
        setState(() {
          _data = res[0] as Map<String, dynamic>;
          _orders = res[1] as List<dynamic>;
        });
      }
    } catch (_) {} finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showOrderDetail(Map<String, dynamic> o) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text((o['invoice_number'] ?? 'Detail Nota').toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pelanggan: ${o['customer_name'] ?? '-'}'),
            Text('No. WA: ${o['customer_phone'] ?? '-'}'),
            Text('Status: ${(o['status'] ?? '-').toString().toUpperCase()}'),
            Text('Pembayaran: ${o['payment_status'] == 'lunas' ? 'LUNAS' : 'BELUM LUNAS'}'),
            Text('Total: Rp ${o['total_amount'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold)),
            if ((o['customer_address'] ?? '').toString().isNotEmpty)
              Text('Alamat: ${o['customer_address']}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: _statCard('Omzet Hari Ini', 'Rp ${_data['today_revenue'] ?? 0}', Icons.payments_outlined)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Nota Hari Ini', '${_data['today_orders'] ?? 0} Nota', Icons.receipt_long)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _statCard('Dalam Antrean', '${_data['in_queue'] ?? 0}', Icons.local_laundry_service)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Selesai Hari Ini', '${_data['completed_today'] ?? 0}', Icons.check_circle_outline)),
            ],
          ),
          const SizedBox(height: 18),
          const Text('Riwayat & Antrean Terbaru', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AdminColors.slate900)),
          const SizedBox(height: 10),
          if (_orders.isEmpty)
            const AdminCard(child: Text('Belum ada transaksi.', style: TextStyle(color: AdminColors.slate500)))
          else
            ..._orders.take(20).map((item) {
              final o = item as Map<String, dynamic>;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () => _showOrderDetail(o),
                  borderRadius: BorderRadius.circular(14),
                  child: AdminCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text((o['invoice_number'] ?? '#').toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: AdminColors.indigo)),
                      subtitle: Text('${o['customer_name'] ?? '-'} • ${(o['status'] ?? '-').toString().toUpperCase()}'),
                      trailing: Text('Rp ${o['total_amount'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AdminColors.indigo, size: 22),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, color: AdminColors.slate500)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AdminColors.slate900)),
        ],
      ),
    );
  }
}
