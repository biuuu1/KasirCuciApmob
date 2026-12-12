// Tab Kelola Kasir, Kurir, & Radius Maksimal Antar (konversi dari frontend/src/admin/pages/tabs/StaffTab.jsx).
import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../admin_store.dart';
import '../../components/admin_ui.dart';

class StaffTab extends StatefulWidget {
  final AdminStore store;

  const StaffTab({super.key, required this.store});

  @override
  State<StaffTab> createState() => _StaffTabState();
}

class _StaffTabState extends State<StaffTab> {
  List<dynamic> _users = [];
  late TextEditingController _radiusCtrl;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _radiusCtrl = TextEditingController(text: widget.store.maxRadiusKm.toString());
    _load();
  }

  @override
  void dispose() {
    _radiusCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await ApiService.listAdminUsers();
      if (mounted) setState(() => _users = list);
    } catch (_) {} finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveRadius() async {
    final km = int.tryParse(_radiusCtrl.text.trim()) ?? 5;
    try {
      await widget.store.saveMaxRadius(km);
      if (mounted) showAdminToast(context, 'Batas radius antar disimpan: $km KM (sinkron ke Kasir).');
    } catch (e) {
      if (mounted) showAdminToast(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(number: 1, title: 'Batas Maksimal Jarak Kurir', subtitle: 'Sinkron ke validasi POS Kasir'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _radiusCtrl,
                      keyboardType: TextInputType.number,
                      decoration: adminInputDecoration('Radius Maksimal (KM)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  AdminPrimaryButton(label: 'Simpan', onPressed: _saveRadius),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ..._users.map((u) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AdminCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(u['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${u['role']} • ${u['cashier_code'] ?? u['email'] ?? '-'}'),
                  trailing: u['role'] == 'kasir'
                      ? IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () async {
                            await ApiService.deleteAdminUser(u['id'].toString());
                            _load();
                          },
                        )
                      : null,
                ),
              ),
            )),
      ],
    );
  }
}
