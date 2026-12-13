// State global Kasir (konversi dari frontend/src/context/AppContext.jsx).
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/security.dart';

class AppContext extends ChangeNotifier {
  Map<String, dynamic>? session;
  Map<String, dynamic> outlet = {
    'name': 'Cahaya Laundry',
    'address': 'Surakarta',
    'phone': '',
    'logo': null,
    'footer': '',
    'maxDeliveryRadiusKm': 5,
  };
  List<dynamic> services = [];
  List<dynamic> couriers = [];
  List<dynamic> orders = [];
  bool loading = false;
  String? error;

  bool get isLoggedIn => session != null;

  Future<void> loadInitialData() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        ApiService.getSettings(),
        ApiService.listServices(),
        ApiService.listCouriers(),
      ]);
      final s = results[0] as Map<String, dynamic>;
      outlet = {
        'name': s['outlet_name'] ?? 'Cahaya Laundry',
        'address': s['outlet_address'] ?? 'Surakarta',
        'phone': s['outlet_phone'] ?? '',
        'logo': s['logo_data'],
        'footer': s['receipt_footer'] ?? '',
        'maxDeliveryRadiusKm': num.tryParse('${s['max_delivery_radius_km']}')?.toInt() ?? 5,
      };
      services = results[1] as List<dynamic>;
      couriers = results[2] as List<dynamic>;
      if (isLoggedIn) {
        orders = await ApiService.listOrders();
      }
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loginKasir(String code) async {
    final data = await ApiService.loginKasir(code);
    session = data['user'] as Map<String, dynamic>?;
    await LocationStorage.saveLoginLocation(
      lat: -7.5592,
      lng: 110.8561,
      role: 'kasir',
      label: 'Kasir ${session?['cashier_code'] ?? code}',
    );
    await loadInitialData();
  }

  Future<void> logout() async {
    await ApiService.logout();
    session = null;
    orders = [];
    notifyListeners();
  }

  Future<void> refreshOrders() async {
    if (!isLoggedIn) return;
    orders = await ApiService.listOrders();
    notifyListeners();
  }

  Future<void> createOrder(Map<String, dynamic> payload) async {
    final created = await ApiService.createOrder(payload);
    orders = [created, ...orders];
    notifyListeners();
  }

  Future<void> updateStatus(String id, String status) async {
    await ApiService.updateOrderStatus(id, status);
    await refreshOrders();
  }
}
