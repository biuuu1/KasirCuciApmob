// Auth state Admin (konversi dari frontend/src/admin/auth.jsx) + simpan lokasi saat login.
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/security.dart';

class AdminAuth extends ChangeNotifier {
  Map<String, dynamic>? user;

  bool get isLoggedIn => user != null;

  // Login Admin ke API Laravel dan simpan token JWT.
  Future<void> login(String email, String password) async {
    final data = await ApiService.loginAdmin(email, password);
    final u = data['user'] as Map<String, dynamic>?;
    if (u?['role'] != 'admin') {
      await ApiService.setToken(null);
      throw Exception('Akun ini bukan akun admin.');
    }
    user = u;
    await LocationStorage.saveLoginLocation(
      lat: -7.5592,
      lng: 110.8561,
      role: 'admin',
      label: 'Outlet Admin (${u?['name'] ?? 'Admin'})',
    );
    notifyListeners();
  }

  // Registrasi akun Admin baru.
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final data = await ApiService.registerAdmin(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
    user = data['user'] as Map<String, dynamic>?;
    notifyListeners();
  }

  // Hapus token JWT dan kosongkan sesi Admin.
  Future<void> logout() async {
    await ApiService.logout();
    user = null;
    notifyListeners();
  }
}
