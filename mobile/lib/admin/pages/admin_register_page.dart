// Halaman Daftar Admin Baru (konversi dari frontend/src/admin/pages/Register.jsx).
import 'package:flutter/material.dart';
import '../admin_auth.dart';
import '../components/admin_ui.dart';

class AdminRegisterPage extends StatefulWidget {
  final AdminAuth auth;
  final VoidCallback onSuccess;
  final VoidCallback onBack;

  const AdminRegisterPage({
    super.key,
    required this.auth,
    required this.onSuccess,
    required this.onBack,
  });

  @override
  State<AdminRegisterPage> createState() => _AdminRegisterPageState();
}

class _AdminRegisterPageState extends State<AdminRegisterPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _busy = false;
  String _err = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty || _pwCtrl.text.length < 6) {
      setState(() => _err = 'Lengkapi nama, email valid, dan sandi minimal 6 karakter.');
      return;
    }
    setState(() {
      _busy = true;
      _err = '';
    });
    try {
      await widget.auth.register(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        phone: _phoneCtrl.text,
        password: _pwCtrl.text,
      );
      if (mounted) widget.onSuccess();
    } catch (e) {
      if (mounted) setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  const Text('Daftar Admin Baru', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(controller: _nameCtrl, decoration: adminInputDecoration('Nama Lengkap')),
                  const SizedBox(height: 12),
                  TextField(controller: _emailCtrl, decoration: adminInputDecoration('Email')),
                  const SizedBox(height: 12),
                  TextField(controller: _phoneCtrl, decoration: adminInputDecoration('No. WhatsApp')),
                  const SizedBox(height: 12),
                  TextField(controller: _pwCtrl, obscureText: true, decoration: adminInputDecoration('Kata Sandi')),
                  const SizedBox(height: 16),
                  AdminPrimaryButton(label: _busy ? 'Mendaftar...' : 'Daftar Sekarang', onPressed: _busy ? null : _submit),
                  if (_err.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(_err, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontSize: 12.5)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
