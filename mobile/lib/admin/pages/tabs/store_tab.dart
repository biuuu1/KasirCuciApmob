// Tab Pengaturan Toko & Logo (konversi dari frontend/src/admin/pages/tabs/StoreTab.jsx).
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../admin_store.dart';
import '../../components/admin_ui.dart';

class StoreTab extends StatefulWidget {
  final AdminStore store;

  const StoreTab({super.key, required this.store});

  @override
  State<StoreTab> createState() => _StoreTabState();
}

class _StoreTabState extends State<StoreTab> {
  late TextEditingController _nameCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _phoneCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.store.name);
    _addrCtrl = TextEditingController(text: widget.store.address);
    _phoneCtrl = TextEditingController(text: widget.store.phone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addrCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveInfo() async {
    if (_nameCtrl.text.trim().isEmpty) {
      showAdminToast(context, 'Nama toko wajib diisi.', isError: true);
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.store.saveStoreInfo(
        newName: _nameCtrl.text,
        newAddress: _addrCtrl.text,
        newPhone: _phoneCtrl.text,
      );
      if (mounted) showAdminToast(context, 'Informasi toko disimpan (sinkron ke Kasir).');
    } catch (e) {
      if (mounted) showAdminToast(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAndUploadLogo() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    setState(() => _saving = true);
    try {
      await widget.store.saveLogo(File(picked.path));
      if (mounted) showAdminToast(context, 'Logo toko berhasil diunggah.');
    } catch (e) {
      if (mounted) showAdminToast(context, 'Gagal upload logo: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                number: 1,
                title: 'Identitas Toko & Struk',
                subtitle: 'Tampil di header nota Kasir dan PDF',
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Toko / Outlet',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _addrCtrl,
                decoration: const InputDecoration(
                  labelText: 'Alamat Outlet',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'No. Telepon / WhatsApp Outlet',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _saving ? null : _saveInfo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.indigo,
                  foregroundColor: Colors.white,
                ),
                child: Text(_saving ? 'Menyimpan...' : 'Simpan Identitas Toko'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                number: 2,
                title: 'Logo Toko',
                subtitle: 'Tersimpan di Supabase Storage',
              ),
              const SizedBox(height: 12),
              if (widget.store.logoUrl != null && widget.store.logoUrl!.isNotEmpty)
                Center(
                  child: Image.network(widget.store.logoUrl!, height: 72, fit: BoxFit.contain),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : _pickAndUploadLogo,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Pilih Logo'),
                    ),
                  ),
                  if (widget.store.logoUrl != null) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _saving ? null : () => widget.store.removeLogo(),
                      child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
