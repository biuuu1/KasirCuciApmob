// Penghubung REST API Laravel KasirCuci lengkap (Auth, Kasir, Kurir, Admin).
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => message;
}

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
    throw ApiException(res.statusCode, (body['message'] ?? 'Permintaan gagal (${res.statusCode})').toString());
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

  static Future<Map<String, dynamic>> registerAdmin({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: await _headers(),
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
        'password_confirmation': password,
      }),
    );
    final data = _decode(res);
    if (data['access_token'] != null) await setToken(data['access_token'].toString());
    return data;
  }

  static Future<Map<String, dynamic>> sendResetCode(String email) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: await _headers(),
      body: jsonEncode({'email': email.trim()}),
    );
    return _decode(res);
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: await _headers(),
      body: jsonEncode({
        'email': email.trim(),
        'code': code.trim(),
        'password': password,
        'password_confirmation': password,
      }),
    );
    return _decode(res);
  }

  static Future<Map<String, dynamic>> loginKasir(String code) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/cashier-login'),
      headers: await _headers(),
      body: jsonEncode({'code': code.trim().toUpperCase()}),
    );
    final data = _decode(res);
    if (data['access_token'] != null) await setToken(data['access_token'].toString());
    return data;
  }

  static Future<Map<String, dynamic>> me() async {
    final res = await http.get(Uri.parse('$baseUrl/auth/me'), headers: await _headers(jsonBody: false));
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<void> logout() async {
    try {
      await http.post(Uri.parse('$baseUrl/auth/logout'), headers: await _headers());
    } finally {
      await setToken(null);
    }
  }

  // ---------- SETTINGS ----------
  static Future<Map<String, dynamic>> getSettings({bool admin = false}) async {
    final path = admin ? '/admin/settings' : '/settings';
    final res = await http.get(Uri.parse('$baseUrl$path'), headers: await _headers(jsonBody: false));
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<Map<String, dynamic>> updateAdminSettings(Map<String, dynamic> payload) async {
    final res = await http.put(
      Uri.parse('$baseUrl/admin/settings'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<String?> uploadStoreLogo(Uint8List bytes, String filename) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/admin/settings/logo'));
    req.headers.addAll(await _headers(jsonBody: false));
    req.files.add(http.MultipartFile.fromBytes('logo', bytes, filename: filename));
    final res = await http.Response.fromStream(await req.send());
    final data = _decode(res);
    final inner = data['data'] as Map<String, dynamic>?;
    return (inner?['logo_data'] ?? data['url'])?.toString();
  }

  // ---------- KASIR: CATALOG, ORDERS, DELIVERY ----------
  static Future<Map<String, dynamic>?> lookupCustomer(String phone) async {
    final res = await http.get(
      Uri.parse('$baseUrl/customers/lookup?phone=${Uri.encodeComponent(phone)}'),
      headers: await _headers(jsonBody: false),
    );
    return _decode(res)['data'] as Map<String, dynamic>?;
  }

  static List<dynamic> _extractList(dynamic raw) {
    if (raw is List<dynamic>) return raw;
    if (raw is Map<String, dynamic> && raw['data'] is List<dynamic>) {
      return raw['data'] as List<dynamic>;
    }
    return [];
  }

  static Future<List<dynamic>> listServices() async {
    final res = await http.get(Uri.parse('$baseUrl/services'), headers: await _headers(jsonBody: false));
    return _extractList(_decode(res)['data']);
  }

  static Future<List<dynamic>> listCategories() async {
    final res = await http.get(Uri.parse('$baseUrl/categories'), headers: await _headers(jsonBody: false));
    return _extractList(_decode(res)['data']);
  }

  static Future<List<dynamic>> listCouriers() async {
    final res = await http.get(Uri.parse('$baseUrl/couriers'), headers: await _headers(jsonBody: false));
    return _extractList(_decode(res)['data']);
  }

  static Future<List<dynamic>> listOrders() async {
    final res = await http.get(Uri.parse('$baseUrl/orders'), headers: await _headers(jsonBody: false));
    return _extractList(_decode(res)['data']);
  }

  static Future<Map<String, dynamic>> createOrder(Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<Map<String, dynamic>> updateOrder(String id, Map<String, dynamic> payload) async {
    final res = await http.put(
      Uri.parse('$baseUrl/orders/$id'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<Map<String, dynamic>> updateOrderStatus(String id, String status, {String? paymentStatus}) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/orders/$id/status'),
      headers: await _headers(),
      body: jsonEncode({
        'status': status,
        'payment_status': ?paymentStatus,
      }),
    );
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<Map<String, dynamic>> assignCourier(String orderId, String courierId) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/orders/$orderId/assign-courier'),
      headers: await _headers(),
      body: jsonEncode({'courier_id': courierId}),
    );
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<Map<String, dynamic>> uploadDeliveryProof({
    required String orderId,
    required String receivedBy,
    required Uint8List receiptBytes,
    required String receiptFilename,
    Uint8List? paymentBytes,
    String? paymentFilename,
    bool codPaid = false,
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/deliveries/$orderId/proof'));
    req.headers.addAll(await _headers(jsonBody: false));
    req.fields['received_by'] = receivedBy;
    req.fields['cod_paid'] = codPaid ? '1' : '0';
    req.files.add(http.MultipartFile.fromBytes('proof_image', receiptBytes, filename: receiptFilename));
    if (paymentBytes != null) {
      req.files.add(http.MultipartFile.fromBytes('payment_proof_image', paymentBytes, filename: paymentFilename ?? 'payment.jpg'));
    }
    final res = await http.Response.fromStream(await req.send());
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  // ---------- ADMIN: DASHBOARD, SERVICES, USERS ----------
  static Future<Map<String, dynamic>> getAdminDashboard() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/dashboard'), headers: await _headers(jsonBody: false));
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<List<dynamic>> listAdminUsers() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/users'), headers: await _headers(jsonBody: false));
    return _extractList(_decode(res)['data']);
  }

  static Future<Map<String, dynamic>> createAdminUser(Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/admin/users'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<void> deleteAdminUser(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/admin/users/$id'), headers: await _headers(jsonBody: false));
    _decode(res);
  }

  static Future<Map<String, dynamic>> createService(Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/admin/services'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return (_decode(res)['data'] as Map<String, dynamic>?) ?? {};
  }

  static Future<void> deleteService(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/admin/services/$id'), headers: await _headers(jsonBody: false));
    _decode(res);
  }
}
