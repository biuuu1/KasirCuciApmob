// Tab Template Chat WhatsApp & Catatan Kaki Nota (konversi dari frontend/src/admin/pages/tabs/ChatTab.jsx).
import 'package:flutter/material.dart';
import '../../admin_store.dart';
import '../../components/admin_ui.dart';

class ChatTab extends StatefulWidget {
  final AdminStore store;

  const ChatTab({super.key, required this.store});

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  late TextEditingController _masukCtrl;
  late TextEditingController _selesaiCtrl;
  late TextEditingController _diantarCtrl;
  late TextEditingController _footerCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final tpl = (widget.store.uiConfig['wa_templates'] as Map?) ?? {};
    _masukCtrl = TextEditingController(text: (tpl['masuk'] ?? '').toString());
    _selesaiCtrl = TextEditingController(text: (tpl['selesai'] ?? '').toString());
    _diantarCtrl = TextEditingController(text: (tpl['diantar'] ?? '').toString());
    _footerCtrl = TextEditingController(text: widget.store.receiptFooter);
  }

  @override
  void dispose() {
    _masukCtrl.dispose();
    _selesaiCtrl.dispose();
    _diantarCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.store.saveChatAndFooter(
        templates: {
          'masuk': _masukCtrl.text,
          'selesai': _selesaiCtrl.text,
          'diantar': _diantarCtrl.text,
        },
        footer: _footerCtrl.text,
      );
      if (mounted) showAdminToast(context, 'Template chat & catatan kaki nota disimpan.');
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
            title: 'Template Chat & Catatan Kaki Nota',
            subtitle: 'Gunakan {nama} dan {nota} sebagai variabel otomatis',
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _masukCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Template WA: Pesanan Masuk',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _selesaiCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Template WA: Cucian Selesai',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _diantarCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Template WA: Sedang Diantar',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _footerCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Catatan Kaki Nota (receipt_footer)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.indigo,
              foregroundColor: Colors.white,
            ),
            child: Text(_saving ? 'Menyimpan...' : 'Simpan Pengaturan Chat & Nota'),
          ),
        ],
      ),
    );
  }
}
