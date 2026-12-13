// Dashboard Ringkasan Omzet & Antrean Admin (konversi dari frontend/src/admin/pages/Queue.jsx).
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
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.getAdminDashboard();
      if (mounted) setState(() => _data = res);
    } catch (_) {} finally {
      if (mounted) setState(() => _loading = false);
    }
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
