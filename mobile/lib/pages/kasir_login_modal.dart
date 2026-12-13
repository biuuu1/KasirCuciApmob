// Modal Login Kasir KSR-xxxx (konversi dari frontend/src/components/LoginModal.jsx).
import 'package:flutter/material.dart';
import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';

class KasirLoginModal extends StatefulWidget {
  final AppContext app;

  const KasirLoginModal({super.key, required this.app});

  @override
  State<KasirLoginModal> createState() => _KasirLoginModalState();
}

class _KasirLoginModalState extends State<KasirLoginModal> {
  final _codeCtrl = TextEditingController();
  bool _busy = false;
  String _err = '';

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _codeCtrl.text.trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{3}-\d{4}$').hasMatch(code)) {
      setState(() => _err = 'Format kode: KSR-0000');
      return;
    }
    setState(() {
      _busy = true;
      _err = '';
    });
    try {
      await widget.app.loginKasir(code);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Masuk ke KasirCuci', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Gunakan kode akses kasir dari Admin untuk memulai shift.', style: TextStyle(fontSize: 12.5)),
          const SizedBox(height: 12),
          TextField(
            controller: _codeCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: adminInputDecoration('Kode Unik Kasir', hint: 'KSR-8492'),
          ),
          if (_err.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(_err, style: const TextStyle(color: Colors.red, fontSize: 12)),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Batal')),
        ElevatedButton(
          onPressed: _busy ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AdminColors.indigo, foregroundColor: Colors.white),
          child: Text(_busy ? 'Memeriksa...' : 'Masuk Sekarang'),
        ),
      ],
    );
  }
}
