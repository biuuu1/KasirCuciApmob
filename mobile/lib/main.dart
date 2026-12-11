import 'package:flutter/material.dart';
import 'admin/admin_store.dart';
import 'admin/pages/settings_page.dart';

void main() {
  runApp(const KasirCuciPreviewApp());
}

class KasirCuciPreviewApp extends StatelessWidget {
  const KasirCuciPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AdminStore();
    return MaterialApp(
      title: 'KasirCuci — Pengaturan Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
        useMaterial3: true,
      ),
      home: SettingsPage(store: store),
    );
  }
}
