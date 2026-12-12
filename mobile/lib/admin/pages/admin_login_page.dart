// Halaman Login Admin dengan Rate Limiting (konversi dari frontend/src/admin/pages/Login.jsx).
import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/security.dart';
import '../admin_auth.dart';
import '../components/admin_ui.dart';

class AdminLoginPage extends StatefulWidget {
  final AdminAuth auth;
  final VoidCallback onSuccess;
  final VoidCallback onGoRegister;
  final VoidCallback onBack;

  const AdminLoginPage({
    super.key,
    required this.auth,
    required this.onSuccess,
    required this.onGoRegister,
    required this.onBack,
  });

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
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
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  Future<void> _syncLock() async {
    final left = await LoginRateLimiter.secondsLeft('admin');
    if (!mounted) return;
    setState(() => _secondsLeft = left);
    if (left > 0) {
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
        final s = await LoginRateLimiter.secondsLeft('admin');
        if (!mounted) return;
        setState(() => _secondsLeft = s);
        if (s <= 0) _timer?.cancel();
      });
    }
  }

  Future<void> _submit() async {
    if (_secondsLeft > 0) return;
    if (_emailCtrl.text.trim().isEmpty || _pwCtrl.text.isEmpty) {
      setState(() => _err = 'Isi email dan kata sandi.');
      return;
    }
    setState(() {
      _busy = true;
      _err = '';
    });
    try {
      await widget.auth.login(_emailCtrl.text, _pwCtrl.text);
      await LoginRateLimiter.reset('admin');
      if (mounted) widget.onSuccess();
    } catch (e) {
      final is429 = e is ApiException && e.statusCode == 429;
      final res = await LoginRateLimiter.recordFailure('admin', forceLock: is429);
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
    return Scaffold(
      backgroundColor: AdminColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AdminCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Masuk ke Dashboard Admin',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AdminColors.slate900),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kelola operasional kasir, antrean cucian, dan laporan omzet.',
                    style: TextStyle(fontSize: 12.5, color: AdminColors.slate500),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: adminInputDecoration('Email Admin', hint: 'admin@cahayalaundry.com'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pwCtrl,
                    obscureText: _obscure,
                    decoration: adminInputDecoration('Kata Sandi').copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AdminPrimaryButton(
                    label: locked
                        ? 'Diblokir sementara ($_secondsLeft dtk)'
                        : _busy
                            ? 'Memproses...'
                            : 'Masuk Sekarang',
                    onPressed: (_busy || locked) ? null : _submit,
                  ),
                  if (locked || _err.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      locked
                          ? 'Terlalu banyak percobaan gagal. Coba lagi dalam $_secondsLeft detik.'
                          : _err,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 12.5, fontWeight: FontWeight.w500),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: widget.onGoRegister,
                    child: const Text('Belum punya akun? Daftar Admin Baru'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
