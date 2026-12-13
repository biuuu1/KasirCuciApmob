// Halaman POS Kasir (konversi dari frontend/src/pages/Pos.jsx).
import 'package:flutter/material.dart';
import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';
import '../services/api_service.dart';
import '../utils/brand.dart';

class PosPage extends StatefulWidget {
  final AppContext app;

  const PosPage({super.key, required this.app});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  final _distCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final Map<String, double> _cart = {};
  String _delivery = 'ambil_sendiri';
  String _method = 'tunai';
  bool _express = false;
  bool _busy = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addrCtrl.dispose();
    _distCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  // Cari data pelanggan otomatis berdasarkan nomor WhatsApp.
  Future<void> _lookupCustomer() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.length < 8) return;
    try {
      final c = await ApiService.lookupCustomer(phone);
      if (c != null && mounted) {
        _nameCtrl.text = (c['name'] ?? '').toString();
        if (c['address'] != null) _addrCtrl.text = c['address'].toString();
        showAdminToast(context, 'Data pelanggan ditemukan otomatis.');
      }
    } catch (_) {}
  }

  // Dialog input berat/jumlah desimal (misal 2.75 kg).
  Future<void> _editDecimalQty(Map<String, dynamic> service, double current) async {
    final id = service['id'].toString();
    final ctrl = TextEditingController(text: current > 0 ? current.toString() : '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Berat / Jumlah: ${service['name']}'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: adminInputDecoration('Jumlah (${service['unit'] ?? 'kg'})', hint: 'Contoh: 2.75'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok == true) {
      final val = double.tryParse(ctrl.text.trim().replaceAll(',', '.')) ?? 0;
      setState(() {
        if (val >= 0.01) {
          _cart[id] = val;
        } else {
          _cart.remove(id);
        }
      });
    }
    ctrl.dispose();
  }

  // Hitung total biaya layanan + Express + ongkir kurir.
  int _totalAmount() {
    double sum = 0;
    for (final s in widget.app.services) {
      final id = s['id'].toString();
      final qty = _cart[id] ?? 0;
      if (qty > 0) sum += qty * (double.tryParse('${s['price']}') ?? 0);
    }
    if (_express) sum += 5000;
    if (_delivery == 'antar_jemput') sum += 10000;
    return sum.round();
  }

  void _showReceiptDialog(String customerName, int total, String method, String delivery) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.receipt_long, color: AdminColors.indigo),
            SizedBox(width: 8),
            Text('Nota Transaksi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              (widget.app.outlet['name'] ?? Brand.appName).toString().toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace'),
            ),
            const Divider(),
            Text('Pelanggan: $customerName', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
            Text('Pengiriman: ${delivery == 'antar_jemput' ? 'Antar Kurir' : 'Ambil di Outlet'}', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
            Text('Pembayaran: ${method.toUpperCase()}', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
            const Divider(),
            Text('TOTAL: Rp $total', style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace', fontSize: 14)),
            if ((widget.app.outlet['footer'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(widget.app.outlet['footer'].toString(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontFamily: 'monospace')),
            ],
          ],
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  // Validasi form, cek batas radius Admin, lalu kirim transaksi ke POST /orders.
  Future<void> _checkout() async {
    if (!widget.app.isLoggedIn) {
      showAdminToast(context, 'Silakan login kasir terlebih dahulu.', isError: true);
      return;
    }
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty || _cart.isEmpty) {
      showAdminToast(context, 'Lengkapi nama, No. WA, dan minimal 1 layanan.', isError: true);
      return;
    }
    final maxRadius = double.tryParse('${widget.app.outlet['maxDeliveryRadiusKm']}') ?? 5.0;
    if (_delivery == 'antar_jemput') {
      final dist = double.tryParse(_distCtrl.text.trim().replaceAll(',', '.')) ?? 0;
      if (dist > maxRadius) {
        showAdminToast(context, 'Jarak pengantaran ($dist km) melebihi batas maksimal $maxRadius km dari Admin.', isError: true);
        return;
      }
    }
    setState(() => _busy = true);
    try {
      final customerName = _nameCtrl.text.trim();
      final total = _totalAmount();
      final method = _method;
      final delivery = _delivery;
      final items = _cart.entries
          .where((e) => e.value > 0)
          .map((e) => {'product_id': int.tryParse(e.key) ?? e.key, 'quantity': e.value})
          .toList();
      await widget.app.createOrder({
        'customer_name': customerName,
        'customer_phone': _phoneCtrl.text.replaceAll(RegExp(r'\D'), ''),
        'customer_address': _addrCtrl.text.trim(),
        'delivery_type': delivery,
        'service_type': _express ? 'express' : 'reguler',
        'payment_method': method,
        'payment_status': method == 'nanti' ? 'belum_lunas' : 'lunas',
        'paid_amount': method == 'nanti' ? 0 : total,
        'delivery_notes': _noteCtrl.text.trim(),
        'items': items,
      });
      if (!mounted) return;
      setState(() {
        _cart.clear();
        _nameCtrl.clear();
        _phoneCtrl.clear();
        _addrCtrl.clear();
        _distCtrl.clear();
        _noteCtrl.clear();
        _express = false;
      });
      showAdminToast(context, 'Transaksi berhasil disimpan!');
      _showReceiptDialog(customerName, total, method, delivery);
    } catch (e) {
      if (mounted) showAdminToast(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _totalAmount();
    final maxRadius = widget.app.outlet['maxDeliveryRadiusKm'] ?? 5;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(number: 1, title: 'Data Pelanggan', subtitle: 'Ketik No. WA untuk auto-fill'),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: adminInputDecoration('No. WhatsApp').copyWith(
                  suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _lookupCustomer),
                ),
              ),
              const SizedBox(height: 10),
              TextField(controller: _nameCtrl, decoration: adminInputDecoration('Nama Pelanggan')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Ambil di Outlet'),
                      selected: _delivery == 'ambil_sendiri',
                      onSelected: (_) => setState(() => _delivery = 'ambil_sendiri'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Antar Kurir (+Rp 10rb)'),
                      selected: _delivery == 'antar_jemput',
                      onSelected: (_) => setState(() => _delivery = 'antar_jemput'),
                    ),
                  ),
                ],
              ),
              if (_delivery == 'antar_jemput') ...[
                const SizedBox(height: 10),
                TextField(controller: _addrCtrl, decoration: adminInputDecoration('Alamat Pengantaran')),
                const SizedBox(height: 10),
                TextField(
                  controller: _distCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: adminInputDecoration('Jarak Antar (km)', hint: 'Maksimal $maxRadius km dari Admin'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(number: 2, title: 'Pilih Layanan', subtitle: 'Ketuk angka untuk input desimal (misal 2.75 kg)'),
              const SizedBox(height: 10),
              if (widget.app.services.isEmpty)
                const Text('Belum ada layanan.', style: TextStyle(color: AdminColors.slate500))
              else
                ...widget.app.services.map((s) {
                  final id = s['id'].toString();
                  final qty = _cart[id] ?? 0;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () => _editDecimalQty(s as Map<String, dynamic>, qty),
                    title: Text(s['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text('Rp ${s['price']} / ${s['unit'] ?? 'kg'}', style: const TextStyle(fontSize: 12)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: qty > 0 ? () => setState(() => _cart[id] = (qty - 1).clamp(0, 999)) : null,
                        ),
                        InkWell(
                          onTap: () => _editDecimalQty(s as Map<String, dynamic>, qty),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            child: Text(
                              qty % 1 == 0 ? qty.toStringAsFixed(0) : qty.toStringAsFixed(2),
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AdminColors.indigo),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, color: AdminColors.indigo),
                          onPressed: () => setState(() => _cart[id] = qty + 1),
                        ),
                      ],
                    ),
                  );
                }),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Layanan Express (+Rp 5.000)'),
                value: _express,
                onChanged: (v) => setState(() => _express = v),
              ),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: adminInputDecoration('Metode Pembayaran'),
                items: const [
                  DropdownMenuItem(value: 'tunai', child: Text('Tunai')),
                  DropdownMenuItem(value: 'qris', child: Text('QRIS')),
                  DropdownMenuItem(value: 'nanti', child: Text('Bayar Nanti / COD')),
                ],
                onChanged: (v) => setState(() => _method = v ?? 'tunai'),
              ),
              const SizedBox(height: 10),
              TextField(controller: _noteCtrl, decoration: adminInputDecoration('Catatan Khusus (opsional)')),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Bayar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('Rp $total', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AdminColors.indigo)),
                ],
              ),
              const SizedBox(height: 12),
              AdminPrimaryButton(
                label: _busy ? 'Memproses...' : 'Simpan & Proses Nota',
                onPressed: _busy ? null : _checkout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
