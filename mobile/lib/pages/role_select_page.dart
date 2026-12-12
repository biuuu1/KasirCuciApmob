// Halaman Pilih Role (konversi dari frontend/src/admin/pages/RoleSelect.jsx).
import 'package:flutter/material.dart';
import '../admin/components/admin_ui.dart';
import '../utils/brand.dart';

class RoleSelectPage extends StatelessWidget {
  final VoidCallback onSelectKasir;
  final VoidCallback onSelectAdmin;

  const RoleSelectPage({
    super.key,
    required this.onSelectKasir,
    required this.onSelectAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.bg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AdminCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.local_laundry_service, size: 48, color: AdminColors.indigo),
                  const SizedBox(height: 12),
                  const Text(
                    Brand.appName,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AdminColors.slate900),
                  ),
                  const Text(
                    Brand.tagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AdminColors.slate500),
                  ),
                  const SizedBox(height: 24),
                  _roleTile(
                    icon: Icons.point_of_sale,
                    title: 'Masuk sebagai Kasir',
                    subtitle: 'Catat transaksi, antrean cucian, dan pengantaran',
                    onTap: onSelectKasir,
                  ),
                  const SizedBox(height: 12),
                  _roleTile(
                    icon: Icons.admin_panel_settings_outlined,
                    title: 'Masuk sebagai Admin',
                    subtitle: 'Kelola omzet, layanan, kasir/kurir, dan pengaturan toko',
                    onTap: onSelectAdmin,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AdminColors.inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AdminColors.indigoSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AdminColors.indigo),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AdminColors.slate500)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AdminColors.slate500),
          ],
        ),
      ),
    );
  }
}
