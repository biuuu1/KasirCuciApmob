// Utilitas keamanan: Rate Limiting login + penyimpanan internal lokasi saat login.
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LoginRateLimiter {
  static const int maxAttempts = 2;
  static const int lockSeconds = 30;

  static String _key(String scope) => 'ck_rate_limit_$scope';

  static Future<Map<String, int>> read(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(scope));
    if (raw == null) return {'count': 0, 'lockedUntil': 0};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {
        'count': (map['count'] as num?)?.toInt() ?? 0,
        'lockedUntil': (map['lockedUntil'] as num?)?.toInt() ?? 0,
      };
    } catch (_) {
      return {'count': 0, 'lockedUntil': 0};
    }
  }

  static Future<int> secondsLeft(String scope) async {
    final data = await read(scope);
    final now = DateTime.now().millisecondsSinceEpoch;
    final until = data['lockedUntil'] ?? 0;
    if (until <= now) return 0;
    return ((until - now) / 1000).ceil();
  }

  static Future<({bool locked, int attempts, int secondsLeft})> recordFailure(
    String scope, {
    bool forceLock = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final cur = await read(scope);
    final nextCount = forceLock ? maxAttempts : (cur['count'] ?? 0) + 1;
    final now = DateTime.now().millisecondsSinceEpoch;
    final lockedUntil = nextCount >= maxAttempts ? now + lockSeconds * 1000 : 0;
    await prefs.setString(
      _key(scope),
      jsonEncode({'count': lockedUntil > 0 ? 0 : nextCount, 'lockedUntil': lockedUntil}),
    );
    return (
      locked: lockedUntil > 0,
      attempts: nextCount,
      secondsLeft: lockedUntil > 0 ? lockSeconds : 0,
    );
  }

  static Future<void> reset(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(scope));
  }
}

/// Penyimpanan internal lokasi saat login (koordinat outlet/kasir di perangkat).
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
