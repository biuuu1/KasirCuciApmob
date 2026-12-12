import 'package:flutter/material.dart';
import 'admin/admin_auth.dart';
import 'admin/admin_store.dart';
import 'admin/pages/admin_home_page.dart';
import 'admin/pages/admin_login_page.dart';
import 'admin/pages/admin_register_page.dart';
import 'context/app_context.dart';
import 'pages/kasir_shell_page.dart';
import 'pages/role_select_page.dart';

void main() {
  runApp(const KasirCuciApp());
}

enum _RouteView { roleSelect, kasir, adminLogin, adminRegister, adminHome }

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

  Widget _buildBody() {
    switch (_view) {
      case _RouteView.roleSelect:
        return RoleSelectPage(
          onSelectKasir: () => setState(() => _view = _RouteView.kasir),
          onSelectAdmin: () => setState(() => _view = _adminAuth.isLoggedIn ? _RouteView.adminHome : _RouteView.adminLogin),
        );
      case _RouteView.kasir:
        return KasirShellPage(
          app: _appContext,
          onSwitchRole: () => setState(() => _view = _RouteView.roleSelect),
        );
      case _RouteView.adminLogin:
        return AdminLoginPage(
          auth: _adminAuth,
          onSuccess: () => setState(() => _view = _RouteView.adminHome),
          onGoRegister: () => setState(() => _view = _RouteView.adminRegister),
          onBack: () => setState(() => _view = _RouteView.roleSelect),
        );
      case _RouteView.adminRegister:
        return AdminRegisterPage(
          auth: _adminAuth,
          onSuccess: () => setState(() => _view = _RouteView.adminHome),
          onBack: () => setState(() => _view = _RouteView.adminLogin),
        );
      case _RouteView.adminHome:
        return AdminHomePage(
          auth: _adminAuth,
          store: _adminStore,
          onLogout: () => setState(() => _view = _RouteView.roleSelect),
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
      home: _buildBody(),
    );
  }
}
