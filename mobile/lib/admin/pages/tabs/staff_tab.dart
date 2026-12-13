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

  Future<void> _addStaff(String role) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final pwCtrl = TextEditingController();
    final label = role == 'kasir' ? 'Kasir' : 'Kurir';
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Tambah Akun $label'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: adminInputDecoration('Nama $label')),
              const SizedBox(height: 10),
              TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: adminInputDecoration('Email $label')),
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
          'role': role,
        });
        if (mounted) showAdminToast(context, 'Akun $label berhasil dibuat.');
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

  Future<void> _deleteStaff(Map<String, dynamic> u) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Staff?'),
        content: Text('Yakin ingin menghapus akun "${u['name']}"?'),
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
  }

  Widget _staffCard(Map<String, dynamic> u) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AdminCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: AdminColors.indigoSoft,
            child: Icon(
              u['role'] == 'kasir' ? Icons.point_of_sale : Icons.delivery_dining,
              color: AdminColors.indigo,
              size: 20,
            ),
          ),
          title: Text(u['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${u['cashier_code'] ?? u['phone'] ?? u['email'] ?? '-'}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _deleteStaff(u),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final kasirList = _users.where((u) => u['role'] == 'kasir').cast<Map<String, dynamic>>().toList();
    final kurirList = _users.where((u) => u['role'] == 'kurir').cast<Map<String, dynamic>>().toList();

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
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Daftar Kasir', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            TextButton.icon(onPressed: () => _addStaff('kasir'), icon: const Icon(Icons.add, size: 18), label: const Text('Tambah Kasir')),
          ],
        ),
        if (kasirList.isEmpty)
          const AdminCard(child: Text('Belum ada akun kasir.', style: TextStyle(color: AdminColors.slate500)))
        else
          ...kasirList.map(_staffCard),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Daftar Kurir', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            TextButton.icon(onPressed: () => _addStaff('kurir'), icon: const Icon(Icons.add, size: 18), label: const Text('Tambah Kurir')),
          ],
        ),
        if (kurirList.isEmpty)
          const AdminCard(child: Text('Belum ada akun kurir.', style: TextStyle(color: AdminColors.slate500)))
        else
          ...kurirList.map(_staffCard),
      ],
    );
  }
}
