// Tab Pengaturan Transaksi & Metode Pembayaran (konversi dari frontend/src/admin/pages/tabs/TransTab.jsx).
import 'package:flutter/material.dart';
import '../../admin_store.dart';
import '../../components/admin_ui.dart';

class TransTab extends StatefulWidget {
  final AdminStore store;

  const TransTab({super.key, required this.store});

  @override
  State<TransTab> createState() => _TransTabState();
}

class _TransTabState extends State<TransTab> {
  late bool _tunai;
  late bool _qris;
  late bool _nanti;
  late bool _autoPrint;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final pm = (widget.store.uiConfig['payment_methods'] as Map?) ?? {};
    _tunai = pm['tunai'] != false;
    _qris = pm['qris'] != false;
    _nanti = pm['nanti'] != false;
    _autoPrint = widget.store.uiConfig['auto_print_receipt'] == true;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.store.saveUiConfig({
        'payment_methods': {'tunai': _tunai, 'qris': _qris, 'nanti': _nanti},
        'auto_print_receipt': _autoPrint,
      });
      if (mounted) showAdminToast(context, 'Pengaturan transaksi disimpan.');
    } catch (e) {
      if (mounted) showAdminToast(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            number: 1,
            title: 'Metode Pembayaran & Nota',
            subtitle: 'Atur opsi bayar yang tampil di POS Kasir',
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            title: const Text('Pembayaran Tunai'),
            value: _tunai,
            onChanged: (v) => setState(() => _tunai = v),
          ),
          SwitchListTile(
            title: const Text('Pembayaran QRIS'),
            value: _qris,
            onChanged: (v) => setState(() => _qris = v),
          ),
          SwitchListTile(
            title: const Text('Bayar Nanti / COD'),
            value: _nanti,
            onChanged: (v) => setState(() => _nanti = v),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Cetak Nota Otomatis Setelah Checkout'),
            value: _autoPrint,
            onChanged: (v) => setState(() => _autoPrint = v),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.indigo,
              foregroundColor: Colors.white,
            ),
            child: Text(_saving ? 'Menyimpan...' : 'Simpan Pengaturan Transaksi'),
          ),
        ],
      ),
    );
  }
}
