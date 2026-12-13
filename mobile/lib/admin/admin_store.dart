// State global Pengaturan Admin (konversi dari frontend/src/admin/store.jsx).
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class AdminStore extends ChangeNotifier {
  String name = 'Cahaya Laundry';
  String address = 'Surakarta';
  String phone = '';
  String? logoUrl;
  String receiptFooter = '';
  int maxRadiusKm = 5;

  // Konfigurasi UI yang tersimpan di outlet_settings.ui_config
  Map<String, dynamic> uiConfig = {
    'wa_templates': {
      'masuk': 'Halo {nama}, cucian Anda #{nota} sudah kami terima.',
      'selesai': 'Halo {nama}, cucian #{nota} sudah selesai & siap diambil.',
      'diantar': 'Halo {nama}, pesanan #{nota} sedang diantar kurir.',
    },
    'payment_methods': {'tunai': true, 'qris': true, 'nanti': true},
    'auto_print_receipt': false,
  };

  bool loading = false;
  String? error;

  Future<void> loadSettings() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final s = await ApiService.getSettings(admin: true);
      if (s['outlet_name'] != null) name = s['outlet_name'].toString();
      if (s['outlet_address'] != null) address = s['outlet_address'].toString();
      if (s['outlet_phone'] != null) phone = s['outlet_phone'].toString();
      logoUrl = s['logo_data']?.toString();
      receiptFooter = (s['receipt_footer'] ?? '').toString();
      if (s['max_delivery_radius_km'] != null) {
        maxRadiusKm = num.tryParse('${s['max_delivery_radius_km']}')?.toInt() ?? 5;
      }
      if (s['ui_config'] is Map<String, dynamic>) {
        uiConfig = {...uiConfig, ...(s['ui_config'] as Map<String, dynamic>)};
      }
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> saveStoreInfo({required String newName, required String newAddress, String? newPhone}) async {
    await ApiService.updateAdminSettings({
      'outlet_name': newName.trim(),
      'outlet_address': newAddress.trim(),
      if (newPhone != null) 'outlet_phone': newPhone.trim(),
    });
    name = newName.trim();
    address = newAddress.trim();
    if (newPhone != null) phone = newPhone.trim();
    notifyListeners();
  }

  Future<void> saveLogo(Uint8List bytes, String filename) async {
    final url = await ApiService.uploadStoreLogo(bytes, filename);
    if (url != null && url.isNotEmpty) logoUrl = url;
    notifyListeners();
    await loadSettings();
  }

  Future<void> removeLogo() async {
    await ApiService.updateAdminSettings({'logo_data': null});
    logoUrl = null;
    notifyListeners();
  }

  Future<void> saveMaxRadius(int km) async {
    if (km < 1 || km > 100) throw Exception('Radius harus antara 1 sampai 100 km.');
    await ApiService.updateAdminSettings({'max_delivery_radius_km': km});
    maxRadiusKm = km;
    notifyListeners();
  }

  Future<void> saveChatAndFooter({
    required Map<String, String> templates,
    required String footer,
  }) async {
    final nextUi = {...uiConfig, 'wa_templates': templates};
    await ApiService.updateAdminSettings({
      'receipt_footer': footer.trim(),
      'ui_config': nextUi,
    });
    receiptFooter = footer.trim();
    uiConfig = nextUi;
    notifyListeners();
  }

  Future<void> saveUiConfig(Map<String, dynamic> partial) async {
    final nextUi = {...uiConfig, ...partial};
    await ApiService.updateAdminSettings({'ui_config': nextUi});
    uiConfig = nextUi;
    notifyListeners();
  }
}
