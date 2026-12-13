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

  Future<void> _addCashier() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final pwCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Akun Kasir'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: adminInputDecoration('Nama Kasir')),
              const SizedBox(height: 10),
              TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: adminInputDecoration('Email Kasir')),
              const SizedBox(height: 10),
              TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: adminInputDecoration('No. WhatsApp')),
              const SizedBox(height: 10),
              TextField(controller: pwCtrl, obscureText: true, decoration: adminInputDecoration('Kata Sandi (min 6)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Buat Akun')),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty && emailCtrl.text.trim().isNotEmpty && pwCtrl.text.length >= 6) {
      try {
        await ApiService.createAdminUser({
          'name': nameCtrl.text.trim(),
          'email': emailCtrl.text.trim(),
          'phone': phoneCtrl.text.trim(),
          'password': pwCtrl.text,
          'role': 'kasir',
        });
        if (mounted) showAdminToast(context, 'Akun kasir berhasil dibuat.');
        _load();
      } catch (e) {
        if (mounted) showAdminToast(context, e.toString(), isError: true);
      }
    }
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    pwCtrl.dispose();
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
        AdminPrimaryButton(label: '+ Tambah Kasir Baru', onPressed: _addCashier),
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
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Hapus Kasir?'),
                                content: Text('Yakin ingin menghapus akun kasir "${u['name']}"?'),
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
                              await ApiService.deleteAdminUser(u['id'].toString());
                              _load();
                            }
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
