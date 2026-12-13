import 'package:flutter/material.dart';
import 'admin/admin_auth.dart';
import 'admin/admin_store.dart';
import 'admin/pages/admin_home_page.dart';
import 'admin/pages/admin_login_page.dart';
import 'admin/pages/admin_register_page.dart';
import 'context/app_context.dart';
import 'pages/kasir_shell_page.dart';
import 'pages/location_confirm_page.dart';
import 'pages/role_select_page.dart';
import 'services/api_service.dart';

// Entry point aplikasi Flutter KasirCuci Mobile.
void main() {
  runApp(const KasirCuciApp());
}

enum _RouteView { roleSelect, kasir, adminLogin, adminRegister, locationConfirm, adminHome }

class KasirCuciApp extends StatefulWidget {
  const KasirCuciApp({super.key});

  @override
  State<KasirCuciApp> createState() => _KasirCuciAppState();
}

class _KasirCuciAppState extends State<KasirCuciApp> {
  final _appContext = AppContext();
  final _adminAuth = AdminAuth();
  final _adminStore = AdminStore();
  _RouteView _view = _RouteView.roleSelect;
  bool _restoring = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  // Cek token JWT tersimpan saat aplikasi dibuka agar sesi Admin/Kasir otomatis pulih.
  Future<void> _restoreSession() async {
    try {
      final token = await ApiService.getToken();
      if (token != null && token.isNotEmpty) {
        final me = await ApiService.me();
        final role = me['role']?.toString();
        if (role == 'admin') {
          _adminAuth.user = me;
          _view = _RouteView.adminHome;
        } else if (role == 'kasir') {
          _appContext.session = me;
          _view = _RouteView.kasir;
        }
      }
    } catch (_) {
      await ApiService.setToken(null);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  // Menentukan halaman aktif berdasarkan state navigasi saat ini.
  Widget _buildBody() {
    switch (_view) {
      case _RouteView.roleSelect:
        return RoleSelectPage(
          onSelectKasir: () => setState(() => _view = _RouteView.kasir),
          onSelectAdmin: () => setState(() => _view = _RouteView.adminHome),
        );
      case _RouteView.kasir:
        return KasirShellPage(
          app: _appContext,
          onSwitchRole: () => setState(() => _view = _RouteView.roleSelect),
        );
      case _RouteView.adminLogin:
        return AdminLoginPage(
          auth: _adminAuth,
          onSuccess: () => setState(() => _view = _RouteView.locationConfirm),
          onGoRegister: () => setState(() => _view = _RouteView.adminRegister),
          onBack: () => setState(() => _view = _RouteView.roleSelect),
        );
      case _RouteView.adminRegister:
        return AdminRegisterPage(
          auth: _adminAuth,
          onSuccess: () => setState(() => _view = _RouteView.locationConfirm),
          onBack: () => setState(() => _view = _RouteView.adminLogin),
        );
      case _RouteView.locationConfirm:
        return LocationConfirmPage(
          role: 'admin',
          label: 'Outlet Admin (${_adminAuth.user?['name'] ?? 'Admin'})',
          onContinue: () => setState(() => _view = _RouteView.adminHome),
        );
      case _RouteView.adminHome:
        return AdminHomePage(
          auth: _adminAuth,
          store: _adminStore,
          onLogout: () => setState(() => _view = _RouteView.roleSelect),
          onBack: () => setState(() => _view = _RouteView.roleSelect),
          onGoLogin: () => setState(() => _view = _RouteView.adminLogin),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KasirCuci Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
        useMaterial3: true,
      ),
      home: _restoring
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _buildBody(),
    );
  }
}
