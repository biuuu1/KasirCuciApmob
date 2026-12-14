// Halaman POS Kasir (konversi dari frontend/src/pages/Pos.jsx).
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';
import '../services/api_service.dart';
import '../utils/brand.dart';
import '../utils/security.dart';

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
  double? _pickedLat;
  double? _pickedLng;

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
    final phone = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (phone.length < 8) return;
    try {
      final c = await ApiService.lookupCustomer(phone);
      if (c != null && mounted) {
        final foundName = (c['customer_name'] ?? c['name'] ?? '').toString();
        final foundAddr = (c['customer_address'] ?? c['address'] ?? '').toString();
        if (foundName.isNotEmpty) {
          setState(() {
            _nameCtrl.text = foundName;
            if (foundAddr.isNotEmpty) _addrCtrl.text = foundAddr;
          });
          showAdminToast(context, 'Data pelanggan ditemukan: $foundName');
        }
      }
    } catch (_) {}
  }

  // Hitung jarak Haversine (km) antara dua koordinat.
  double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * math.pi / 180;
    final dLng = (lng2 - lng1) * math.pi / 180;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180) * math.cos(lat2 * math.pi / 180) * math.sin(dLng / 2) * math.sin(dLng / 2);
    return 2 * r * math.asin(math.sqrt(a));
  }

  // Buka peta untuk memilih titik pengantaran dan hitung jarak otomatis dengan batas radius terbaru dari Admin.
  Future<void> _pickDeliveryMap() async {
    final saved = await LocationStorage.getLoginLocation();
    final outletLat = double.tryParse('${saved?['lat']}') ?? -7.5592;
    final outletLng = double.tryParse('${saved?['lng']}') ?? 110.8561;
    var maxRadius = double.tryParse('${widget.app.outlet['maxDeliveryRadiusKm']}') ?? 5.0;
    try {
      final fresh = await ApiService.getSettings();
      final r = double.tryParse('${fresh['max_delivery_radius_km']}');
      if (r != null) {
        maxRadius = r;
        widget.app.outlet['maxDeliveryRadiusKm'] = r.toInt();
      }
    } catch (_) {}
    var picked = LatLng(outletLat, outletLng);
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          final km = _haversineKm(outletLat, outletLng, picked.latitude, picked.longitude);
          final over = km > maxRadius;
          return AlertDialog(
            title: const Text('Pilih Titik Pengantaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 340,
                  height: 250,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: picked,
                        initialZoom: 15,
                        onTap: (_, pt) => setDlg(() => picked = pt),
                      ),
                      children: [
                        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.kasircuci_mobile'),
                        MarkerLayer(markers: [Marker(point: picked, width: 38, height: 38, child: const Icon(Icons.location_on, color: Colors.red, size: 36))]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  over
                      ? 'Jarak ${km.toStringAsFixed(2)} km melebihi batas maksimal $maxRadius km!'
                      : 'Jarak: ${km.toStringAsFixed(2)} km (Maks. $maxRadius km)',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: over ? Colors.red : Colors.green.shade700),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
              ElevatedButton(
                onPressed: over ? null : () => Navigator.pop(ctx, true),
                child: const Text('Gunakan Titik Ini'),
              ),
            ],
          );
        },
      ),
    );
    if (ok == true && mounted) {
      final km = _haversineKm(outletLat, outletLng, picked.latitude, picked.longitude);
      setState(() {
        _pickedLat = picked.latitude;
        _pickedLng = picked.longitude;
        _distCtrl.text = km.toStringAsFixed(2);
      });
      showAdminToast(context, 'Jarak otomatis terhitung: ${km.toStringAsFixed(2)} km');
    }
  }

  // Dialog input berat/jumlah desimal (misal 2.75 kg).
  Future<void> _editDecimalQty(
    Map<String, dynamic> service,
    double current,
  ) async {
    final id = service['id'].toString();
    final ctrl = TextEditingController(
      text: current > 0 ? current.toString() : '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Berat / Jumlah: ${service['name']}'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: adminInputDecoration(
            'Jumlah (${service['unit'] ?? 'kg'})',
            hint: 'Contoh: 2.75',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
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

  void _showReceiptDialog(
    String customerName,
    int total,
    String method,
    String delivery,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.receipt_long, color: AdminColors.indigo),
            SizedBox(width: 8),
            Text(
              'Nota Transaksi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              (widget.app.outlet['name'] ?? Brand.appName)
                  .toString()
                  .toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
            const Divider(),
            Text(
              'Pelanggan: $customerName',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            Text(
              'Pengiriman: ${delivery == 'antar_jemput' ? 'Antar Kurir' : 'Ambil di Outlet'}',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            Text(
              'Pembayaran: ${method.toUpperCase()}',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            const Divider(),
            Text(
              'TOTAL: Rp $total',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
                fontSize: 14,
              ),
            ),
            if ((widget.app.outlet['footer'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                widget.app.outlet['footer'].toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            ],
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // Validasi form, cek batas radius Admin, lalu kirim transaksi ke POST /orders.
  Future<void> _checkout() async {
    if (!widget.app.isLoggedIn) {
      showAdminToast(
        context,
        'Silakan login kasir terlebih dahulu.',
        isError: true,
      );
      return;
    }
    if (_nameCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty ||
        _cart.isEmpty) {
      showAdminToast(
        context,
        'Lengkapi nama, No. WA, dan minimal 1 layanan.',
        isError: true,
      );
      return;
    }
    final maxRadius =
        double.tryParse('${widget.app.outlet['maxDeliveryRadiusKm']}') ?? 5.0;
    if (_delivery == 'antar_jemput') {
      final dist =
          double.tryParse(_distCtrl.text.trim().replaceAll(',', '.')) ?? 0;
      if (dist > maxRadius) {
        showAdminToast(
          context,
          'Jarak pengantaran ($dist km) melebihi batas maksimal $maxRadius km dari Admin.',
          isError: true,
        );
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
          .map(
            (e) => {
              'product_id': int.tryParse(e.key) ?? e.key,
              'quantity': e.value,
            },
          )
          .toList();
      await widget.app.createOrder({
        'customer_name': customerName,
        'customer_phone': _phoneCtrl.text.replaceAll(RegExp(r'\D'), ''),
        'customer_address': _addrCtrl.text.trim(),
        'delivery_type': delivery,
        if (delivery == 'antar_jemput' && _pickedLat != null) 'latitude': _pickedLat,
        if (delivery == 'antar_jemput' && _pickedLng != null) 'longitude': _pickedLng,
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
        _pickedLat = null;
        _pickedLng = null;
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
              const SectionHeader(
                number: 1,
                title: 'Data Pelanggan',
                subtitle: 'Ketik No. WA untuk auto-fill',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                onChanged: (v) {
                  if (v.replaceAll(RegExp(r'\D'), '').length >= 10) _lookupCustomer();
                },
                decoration: adminInputDecoration('No. WhatsApp').copyWith(
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _lookupCustomer,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                decoration: adminInputDecoration('Nama Pelanggan'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Ambil di Outlet'),
                      selected: _delivery == 'ambil_sendiri',
                      onSelected: (_) =>
                          setState(() => _delivery = 'ambil_sendiri'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Antar Kurir (+Rp 10rb)'),
                      selected: _delivery == 'antar_jemput',
                      onSelected: (_) =>
                          setState(() => _delivery = 'antar_jemput'),
                    ),
                  ),
                ],
              ),
              if (_delivery == 'antar_jemput') ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _addrCtrl,
                  decoration: adminInputDecoration('Alamat Pengantaran'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _distCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: adminInputDecoration(
                          'Jarak Antar (km)',
                          hint: 'Maksimal $maxRadius km',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _pickDeliveryMap,
                      icon: const Icon(Icons.map, size: 18),
                      label: const Text('Peta'),
                    ),
                  ],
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
              const SectionHeader(
                number: 2,
                title: 'Pilih Layanan',
                subtitle: 'Ketuk angka untuk input desimal (misal 2.75 kg)',
              ),
              const SizedBox(height: 10),
              if (widget.app.services.isEmpty)
                const Text(
                  'Belum ada layanan.',
                  style: TextStyle(color: AdminColors.slate500),
                )
              else
                ...widget.app.services.map((s) {
                  final id = s['id'].toString();
                  final qty = _cart[id] ?? 0;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () =>
                        _editDecimalQty(s as Map<String, dynamic>, qty),
                    title: Text(
                      s['name'].toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      'Rp ${s['price']} / ${s['unit'] ?? 'kg'}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: qty > 0
                              ? () => setState(
                                  () => _cart[id] = (qty - 1).clamp(0, 999),
                                )
                              : null,
                        ),
                        InkWell(
                          onTap: () =>
                              _editDecimalQty(s as Map<String, dynamic>, qty),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              qty % 1 == 0
                                  ? qty.toStringAsFixed(0)
                                  : qty.toStringAsFixed(2),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AdminColors.indigo,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: AdminColors.indigo,
                          ),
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
                  DropdownMenuItem(
                    value: 'nanti',
                    child: Text('Bayar Nanti / COD'),
                  ),
                ],
                onChanged: (v) => setState(() => _method = v ?? 'tunai'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _noteCtrl,
                decoration: adminInputDecoration('Catatan Khusus (opsional)'),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Bayar',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Text(
                    'Rp $total',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AdminColors.indigo,
                    ),
                  ),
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
