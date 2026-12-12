// Modal Login Kasir KSR-xxxx dengan Rate Limiting (konversi dari frontend/src/components/LoginModal.jsx).
import 'dart:async';
import 'package:flutter/material.dart';
import '../admin/components/admin_ui.dart';
import '../context/app_context.dart';
import '../services/api_service.dart';
import '../utils/security.dart';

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
  int _secondsLeft = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncLock();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _syncLock() async {
    final left = await LoginRateLimiter.secondsLeft('kasir');
    if (!mounted) return;
    setState(() => _secondsLeft = left);
    if (left > 0) {
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
        final s = await LoginRateLimiter.secondsLeft('kasir');
        if (!mounted) return;
        setState(() => _secondsLeft = s);
        if (s <= 0) _timer?.cancel();
      });
    }
  }

  Future<void> _submit() async {
    if (_secondsLeft > 0) return;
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
      await LoginRateLimiter.reset('kasir');
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      final is429 = e is ApiException && e.statusCode == 429;
      final res = await LoginRateLimiter.recordFailure('kasir', forceLock: is429);
      if (!mounted) return;
      if (res.locked) {
        setState(() => _err = '');
        await _syncLock();
      } else {
        setState(() => _err = '$e (Percobaan ${res.attempts}/${LoginRateLimiter.maxAttempts})');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = _secondsLeft > 0;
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
            enabled: !locked,
            textCapitalization: TextCapitalization.characters,
            decoration: adminInputDecoration('Kode Unik Kasir', hint: 'KSR-8492'),
          ),
          if (locked || _err.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              locked ? 'Terlalu banyak percobaan gagal. Coba lagi dalam $_secondsLeft detik.' : _err,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Batal')),
        ElevatedButton(
          onPressed: (_busy || locked) ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AdminColors.indigo, foregroundColor: Colors.white),
          child: Text(locked ? 'Diblokir ($_secondsLeft dtk)' : _busy ? 'Memeriksa...' : 'Masuk Sekarang'),
        ),
      ],
    );
  }
}
