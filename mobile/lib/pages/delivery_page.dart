// Halaman Pengantaran Kurir (konversi dari frontend/src/pages/Delivery.jsx).
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';
import '../services/api_service.dart';

class DeliveryPage extends StatelessWidget {
  final AppContext app;

  const DeliveryPage({super.key, required this.app});

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      showAdminToast(context, 'Tidak dapat membuka tautan eksternal.', isError: true);
    }
  }

  Future<void> _uploadProof(BuildContext context, Map<String, dynamic> order) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    try {
      final bytes = await picked.readAsBytes();
      await ApiService.uploadDeliveryProof(
        orderId: order['id'].toString(),
        receivedBy: (order['customer_name'] ?? 'Pelanggan').toString(),
        receiptBytes: bytes,
        receiptFilename: picked.name.isNotEmpty ? picked.name : 'proof.jpg',
        codPaid: order['payment_status'] != 'lunas',
      );
      await app.refreshOrders();
      if (context.mounted) showAdminToast(context, 'Bukti pengantaran berhasil diunggah.');
    } catch (e) {
      if (context.mounted) showAdminToast(context, 'Gagal upload bukti: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!app.isLoggedIn) {
      return const Center(child: Text('Silakan login kasir untuk melihat pengantaran.'));
    }
    final list = app.orders.where((o) => o['delivery_type'] == 'antar_jemput' && o['status'] != 'batal').toList();
    if (list.isEmpty) {
      return const Center(child: Text('Belum ada pesanan antar kurir.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final o = list[i] as Map<String, dynamic>;
        final addr = (o['customer_address'] ?? '').toString();
        final lat = o['latitude'];
        final lng = o['longitude'];
        final mapsDest = (lat != null && lng != null) ? '$lat,$lng' : Uri.encodeComponent(addr);
        var phone = (o['customer_phone'] ?? '').toString().replaceAll(RegExp(r'\D'), '');
        if (phone.startsWith('0')) phone = '62${phone.substring(1)}';
        if (!phone.startsWith('62') && phone.isNotEmpty) phone = '62$phone';
        return AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text((o['invoice_number'] ?? '#').toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: AdminColors.indigo)),
              Text('${o['customer_name']} • ${(o['customer_address'] ?? '-').toString()}', style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _openUrl(context, 'https://api.whatsapp.com/send?phone=$phone&text=Halo%20${Uri.encodeComponent((o['customer_name'] ?? '').toString())}'),
                    icon: const Icon(Icons.chat, size: 16),
                    label: const Text('WhatsApp'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _openUrl(context, 'https://www.google.com/maps/dir/?api=1&destination=$mapsDest'),
                    icon: const Icon(Icons.map, size: 16),
                    label: const Text('Maps'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _uploadProof(context, o),
                    style: ElevatedButton.styleFrom(backgroundColor: AdminColors.indigo, foregroundColor: Colors.white),
                    icon: const Icon(Icons.camera_alt, size: 16),
                    label: const Text('Upload Bukti'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
