// Halaman Antrean Cucian FIFO (konversi dari frontend/src/pages/Queue.jsx).
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';
import '../services/api_service.dart';

class QueuePage extends StatefulWidget {
  final AppContext app;

  const QueuePage({super.key, required this.app});

  @override
  State<QueuePage> createState() => _QueuePageState();
}

class _QueuePageState extends State<QueuePage> {
  String _filter = 'semua';
  String? _busyId;

  Future<void> _advanceStatus(Map<String, dynamic> o, String next) async {
    final id = o['id'].toString();
    setState(() => _busyId = id);
    try {
      await widget.app.updateStatus(id, next);
      if (mounted) showAdminToast(context, 'Status diubah ke ${next.toUpperCase()}');
    } catch (e) {
      if (mounted) showAdminToast(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _markPaid(Map<String, dynamic> o) async {
    final id = o['id'].toString();
    setState(() => _busyId = id);
    try {
      await ApiService.updateOrderStatus(id, (o['status'] ?? 'antrean').toString(), paymentStatus: 'lunas');
      await widget.app.refreshOrders();
      if (mounted) showAdminToast(context, 'Pesanan ditandai LUNAS.');
    } catch (e) {
      if (mounted) showAdminToast(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _editOrder(Map<String, dynamic> o) async {
    final nameCtrl = TextEditingController(text: (o['customer_name'] ?? '').toString());
    final addrCtrl = TextEditingController(text: (o['customer_address'] ?? '').toString());
    final noteCtrl = TextEditingController(text: (o['delivery_notes'] ?? '').toString());
    var picked = LatLng(
      double.tryParse('${o['latitude']}') ?? -7.5592,
      double.tryParse('${o['longitude']}') ?? 110.8561,
    );
    final isDelivery = o['delivery_type'] == 'antar_jemput';
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text('Edit ${o['invoice_number'] ?? 'Pesanan'}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: adminInputDecoration('Nama Pelanggan')),
                const SizedBox(height: 10),
                TextField(controller: addrCtrl, decoration: adminInputDecoration('Alamat')),
                const SizedBox(height: 10),
                TextField(controller: noteCtrl, decoration: adminInputDecoration('Catatan')),
                if (isDelivery) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 300,
                    height: 180,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: picked,
                          initialZoom: 15,
                          onTap: (_, pt) => setDlg(() => picked = pt),
                        ),
                        children: [
                          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.kasircuci_mobile'),
                          MarkerLayer(markers: [Marker(point: picked, width: 34, height: 34, child: const Icon(Icons.location_on, color: Colors.red, size: 32))]),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Titik: ${picked.latitude.toStringAsFixed(5)}, ${picked.longitude.toStringAsFixed(5)}',
                    style: const TextStyle(fontSize: 11.5, color: AdminColors.indigo),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
          ],
        ),
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      setState(() => _busyId = o['id'].toString());
      try {
        final rawItems = (o['items'] as List<dynamic>?) ?? [];
        final items = rawItems
            .map((it) => {
                  'product_id': it['product_id'],
                  'quantity': double.tryParse('${it['quantity']}') ?? 1,
                })
            .toList();
        await ApiService.updateOrder(o['id'].toString(), {
          'customer_name': nameCtrl.text.trim(),
          'customer_address': addrCtrl.text.trim(),
          'delivery_notes': noteCtrl.text.trim(),
          if (isDelivery) 'latitude': picked.latitude,
          if (isDelivery) 'longitude': picked.longitude,
          if (items.isNotEmpty) 'items': items,
        });
        await widget.app.refreshOrders();
        if (mounted) showAdminToast(context, 'Transaksi berhasil diperbarui.');
      } catch (e) {
        if (mounted) showAdminToast(context, e.toString(), isError: true);
      } finally {
        if (mounted) setState(() => _busyId = null);
      }
    }
    nameCtrl.dispose();
    addrCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _cancelOrder(Map<String, dynamic> o) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan Pesanan?'),
        content: Text('Yakin membatalkan ${o['invoice_number'] ?? 'pesanan ini'}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Tidak')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _advanceStatus(o, 'batal');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.app.isLoggedIn) {
      return const Center(child: Text('Silakan login kasir untuk melihat antrean.'));
    }

    final active = widget.app.orders.where((o) {
      final st = (o['status'] ?? 'antrean').toString();
      if (st == 'diambil' || st == 'diantar' || st == 'batal') return false;
      if (_filter != 'semua' && st != _filter) return false;
      return true;
    }).toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: ['semua', 'antrean', 'proses', 'selesai'].map((f) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f.toUpperCase(), style: const TextStyle(fontSize: 11.5)),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: active.isEmpty
              ? const Center(child: Text('Belum ada antrean cucian aktif.'))
              : RefreshIndicator(
                  onRefresh: widget.app.refreshOrders,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: active.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final o = active[i] as Map<String, dynamic>;
                      final id = o['id'].toString();
                      final status = (o['status'] ?? 'antrean').toString();
                      final next = status == 'antrean'
                          ? 'proses'
                          : status == 'proses'
                              ? 'selesai'
                              : (o['delivery_type'] == 'antar_jemput' ? 'diantar' : 'diambil');
                      final busy = _busyId == id;
                      return AdminCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  (o['invoice_number'] ?? o['invoice'] ?? '#').toString(),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AdminColors.indigo),
                                ),
                                Chip(label: Text(status.toUpperCase(), style: const TextStyle(fontSize: 11))),
                              ],
                            ),
                            Text((o['customer_name'] ?? '-').toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text(
                              'Total: Rp ${o['total_amount'] ?? 0} • ${o['payment_status'] == 'lunas' ? 'LUNAS' : 'BELUM LUNAS'}',
                              style: const TextStyle(fontSize: 12.5, color: AdminColors.slate500),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.end,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (status == 'antrean') ...[
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, color: AdminColors.indigo),
                                    tooltip: 'Edit Transaksi',
                                    onPressed: busy ? null : () => _editOrder(o),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    tooltip: 'Batalkan Transaksi',
                                    onPressed: busy ? null : () => _cancelOrder(o),
                                  ),
                                ],
                                if (o['payment_status'] != 'lunas')
                                  OutlinedButton(
                                    onPressed: busy ? null : () => _markPaid(o),
                                    child: const Text('Tandai Lunas'),
                                  ),
                                ElevatedButton(
                                  onPressed: busy ? null : () => _advanceStatus(o, next),
                                  style: ElevatedButton.styleFrom(backgroundColor: AdminColors.indigo, foregroundColor: Colors.white),
                                  child: Text(busy ? 'Memproses...' : 'Lanjut ke ${next.toUpperCase()}'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
