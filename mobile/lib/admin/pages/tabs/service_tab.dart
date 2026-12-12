// Tab Kelola Layanan Kiloan & Satuan (konversi dari frontend/src/admin/pages/tabs/ServiceTab.jsx).
import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../components/admin_ui.dart';

class ServiceTab extends StatefulWidget {
  const ServiceTab({super.key});

  @override
  State<ServiceTab> createState() => _ServiceTabState();
}

class _ServiceTabState extends State<ServiceTab> {
  List<dynamic> _services = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await ApiService.listServices();
      if (mounted) setState(() => _services = list);
    } catch (_) {} finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addService() async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    String unit = 'kg';
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Layanan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: adminInputDecoration('Nama Layanan')),
            const SizedBox(height: 10),
            TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: adminInputDecoration('Harga (Rp)')),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: unit,
              decoration: adminInputDecoration('Satuan'),
              items: const [
                DropdownMenuItem(value: 'kg', child: Text('Kiloan (kg)')),
                DropdownMenuItem(value: 'pcs', child: Text('Satuan (pcs)')),
              ],
              onChanged: (v) => unit = v ?? 'kg',
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      await ApiService.createService({
        'name': nameCtrl.text.trim(),
        'price': int.tryParse(priceCtrl.text.trim()) ?? 0,
        'unit': unit,
      });
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AdminPrimaryButton(label: '+ Tambah Layanan Baru', onPressed: _addService),
        const SizedBox(height: 12),
        ..._services.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AdminCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Rp ${s['price']} / ${s['unit'] ?? 'kg'}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Hapus Layanan?'),
                          content: Text('Yakin ingin menghapus layanan "${s['name']}"?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) {
                        await ApiService.deleteService(s['id'].toString());
                        _load();
                      }
                    },
                  ),
                ),
              ),
            )),
      ],
    );
  }
}
