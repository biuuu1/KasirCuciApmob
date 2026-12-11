// Pratinjau Tampilan Struk Admin (konversi dari frontend/src/admin/components/Receipt.jsx).
import 'package:flutter/material.dart';
import '../../utils/brand.dart';
import '../admin_store.dart';
import 'admin_ui.dart';

class AdminReceiptPreview extends StatelessWidget {
  final AdminStore store;

  const AdminReceiptPreview({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long, size: 18, color: AdminColors.indigo),
              SizedBox(width: 8),
              Text(
                'Pratinjau Tampilan Struk',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 20),
          if (store.logoUrl != null && store.logoUrl!.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Image.network(
                  store.logoUrl!,
                  height: 48,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.storefront, size: 36),
                ),
              ),
            ),
          Text(
            store.name.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
              fontFamily: 'monospace',
            ),
          ),
          Text(
            store.address,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: AdminColors.slate500, fontFamily: 'monospace'),
          ),
          const SizedBox(height: 10),
          const Text(
            '--------------------------------',
            textAlign: TextAlign.center,
            style: TextStyle(color: AdminColors.slate500, fontFamily: 'monospace'),
          ),
          _row('No. Nota:', 'INV-CONTOH-001', bold: true),
          _row('Pelanggan:', 'Budi Santoso'),
          _row('Layanan:', 'Cuci Kering Lipat (3 kg)'),
          _row('Total:', 'Rp 21.000', bold: true),
          const Text(
            '--------------------------------',
            textAlign: TextAlign.center,
            style: TextStyle(color: AdminColors.slate500, fontFamily: 'monospace'),
          ),
          if (store.receiptFooter.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                store.receiptFooter,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            ),
          const SizedBox(height: 6),
          const Text(
            Brand.poweredBy,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: AdminColors.slate500, fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v, {bool bold = false}) {
    final style = TextStyle(
      fontSize: 11,
      fontFamily: 'monospace',
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(k, style: style), Text(v, style: style)],
      ),
    );
  }
}
