// Penghubung REST API Laravel KasirCuci (konversi dari frontend/src/services/index.js).
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://cuci-kasir-168o.vercel.app/api';
  static const String _tokenKey = 'ck_jwt_token';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> setToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, token);
    }
  }

  static Future<Map<String, String>> _headers({bool jsonBody = true}) async {
    final token = await getToken();
    return {
      'Accept': 'application/json',
      if (jsonBody) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _decode(http.Response res) {
    final body = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    throw Exception(body['message'] ?? 'Permintaan gagal (${res.statusCode})');
  }

  // ---------- AUTH ----------
  static Future<Map<String, dynamic>> loginAdmin(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: await _headers(),
      body: jsonEncode({'email': email.trim(), 'password': password}),
    );
    final data = _decode(res);
    if (data['access_token'] != null) await setToken(data['access_token'].toString());
    return data;
  }

  static Future<Map<String, dynamic>> loginKasir(String code) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/cashier-login'),
      headers: await _headers(),
      body: jsonEncode({'cashier_code': code.trim().toUpperCase()}),
    );
    final data = _decode(res);
    if (data['access_token'] != null) await setToken(data['access_token'].toString());
    return data;
  }

  static Future<void> logout() async {
    try {
      await http.post(Uri.parse('$baseUrl/auth/logout'), headers: await _headers());
    } finally {
      await setToken(null);
    }
  }

  // ---------- SETTINGS (ADMIN & KASIR) ----------
  static Future<Map<String, dynamic>> getSettings({bool admin = false}) async {
    final path = admin ? '/admin/settings' : '/settings';
    final res = await http.get(Uri.parse('$baseUrl$path'), headers: await _headers(jsonBody: false));
    final data = _decode(res);
    return (data['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<Map<String, dynamic>> updateAdminSettings(Map<String, dynamic> payload) async {
    final res = await http.put(
      Uri.parse('$baseUrl/admin/settings'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    final data = _decode(res);
    return (data['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<String?> uploadStoreLogo(File imageFile) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/admin/settings/logo'));
    req.headers.addAll(await _headers(jsonBody: false));
    req.files.add(await http.MultipartFile.fromPath('logo', imageFile.path));
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    final data = _decode(res);
    final inner = data['data'] as Map<String, dynamic>?;
    return (inner?['logo_data'] ?? data['url'])?.toString();
  }

  // ---------- CATALOG & ORDERS (KASIR) ----------
  static Future<List<dynamic>> listServices() async {
    final res = await http.get(Uri.parse('$baseUrl/services'), headers: await _headers(jsonBody: false));
    return (_decode(res)['data'] as List<dynamic>?) ?? [];
  }

  static Future<List<dynamic>> listCouriers() async {
    final res = await http.get(Uri.parse('$baseUrl/couriers'), headers: await _headers(jsonBody: false));
    return (_decode(res)['data'] as List<dynamic>?) ?? [];
  }

  static Future<List<dynamic>> listOrders() async {
    final res = await http.get(Uri.parse('$baseUrl/orders'), headers: await _headers(jsonBody: false));
    return (_decode(res)['data'] as List<dynamic>?) ?? [];
  }

  static Future<Map<String, dynamic>> createOrder(Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<Map<String, dynamic>> updateOrderStatus(String id, String status) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/orders/$id/status'),
      headers: await _headers(),
      body: jsonEncode({'status': status}),
    );
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }
}
