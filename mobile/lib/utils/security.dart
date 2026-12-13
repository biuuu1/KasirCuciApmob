// Penyimpanan internal lokasi saat login (kebutuhan tugas Aplikasi Mobile).
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocationStorage {
  static const String _locKey = 'ck_login_location';

  static Future<void> saveLoginLocation({
    required double lat,
    required double lng,
    required String role,
    String? label,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _locKey,
        jsonEncode({
          'lat': lat,
          'lng': lng,
          'role': role,
          'label': label ?? 'Lokasi Outlet',
          'savedAt': DateTime.now().toIso8601String(),
        }),
      );
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> getLoginLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_locKey);
      if (raw == null) return null;
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
