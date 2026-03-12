import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'token_storage.dart';

class ApiClient {
  static const Duration _timeout = Duration(seconds: 15);

  /// 🔗 Base API URL
  static const String baseUrl =
      'https://startup-backend-odvu.onrender.com/api';

  static bool _authCleared = false; // prevent repeated clears

  /// ---------------- HEADERS ----------------
  static Future<Map<String, String>> jsonHeaders({String? token}) async {
    final savedToken = token ?? await TokenStorage.getToken();

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (savedToken != null && savedToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $savedToken';
    }

    return headers;
  }

  static Future<Map<String, String>> authHeadersOnly({String? token}) async {
    final savedToken = token ?? await TokenStorage.getToken();
    if (savedToken == null || savedToken.isEmpty) return {};
    return {'Authorization': 'Bearer $savedToken'};
  }

  /// ---------------- URI BUILDER ----------------
  static Uri _uri(String endpoint) {
    if (endpoint.startsWith('http')) return Uri.parse(endpoint);
    return Uri.parse('$baseUrl$endpoint');
  }

  /// ---------------- AUTH ERROR HANDLER ----------------
  static Future<void> _handleAuthErrors(http.Response response) async {
    if (response.statusCode == 401 || response.statusCode == 403) {
      debugPrint(
          '🔐 AUTH ERROR (${response.statusCode}) → Clearing token');

      if (!_authCleared) {
        _authCleared = true;
        await TokenStorage.clearAll();
      }
    }
  }

  /// ---------------- GET ----------------
  static Future<http.Response> get(String endpoint, {String? token}) async {
    final uri = _uri(endpoint);
    final headers = await jsonHeaders(token: token);

    try {
      debugPrint('🔹 GET: $uri');
      final response =
          await http.get(uri, headers: headers).timeout(_timeout);

      _logResponse('GET', response);
      await _handleAuthErrors(response);
      return response;
    } on TimeoutException {
      debugPrint('⏱ GET TIMEOUT: $uri');
      rethrow;
    }
  }

  /// ---------------- POST ----------------
  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = _uri(endpoint);
    final headers = await jsonHeaders(token: token);

    try {
      debugPrint('🔹 POST: $uri');
      if (body != null) debugPrint('🔹 BODY: ${jsonEncode(body)}');

      final response = await http
          .post(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(_timeout);

      _logResponse('POST', response);
      await _handleAuthErrors(response);
      return response;
    } on TimeoutException {
      debugPrint('⏱ POST TIMEOUT: $uri');
      rethrow;
    }
  }

  /// ---------------- PUT ----------------
  static Future<http.Response> put(
    String endpoint,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final uri = _uri(endpoint);
    final headers = await jsonHeaders(token: token);
    final encodedBody = jsonEncode(body);

    try {
      debugPrint('🔹 PUT: $uri');
      debugPrint('🔹 BODY: $encodedBody');

      final response = await http
          .put(uri, headers: headers, body: encodedBody)
          .timeout(_timeout);

      _logResponse('PUT', response);
      await _handleAuthErrors(response);
      return response;
    } on TimeoutException {
      debugPrint('⏱ PUT TIMEOUT: $uri');
      rethrow;
    }
  }

  /// ---------------- MULTIPART UPLOAD ----------------
  static Future<http.StreamedResponse> uploadFile({
    required String endpoint,
    required http.MultipartFile file,
    String? token,
  }) async {
    final uri = _uri(endpoint);
    final headers = await authHeadersOnly(token: token);

    try {
      debugPrint('🔹 UPLOAD: $uri');

      final request = http.MultipartRequest('POST', uri)
        ..headers.addAll(headers)
        ..files.add(file);

      final response = await request.send().timeout(_timeout);

      debugPrint('🔹 UPLOAD STATUS: ${response.statusCode}');
      return response;
    } on TimeoutException {
      debugPrint('⏱ UPLOAD TIMEOUT: $uri');
      rethrow;
    }
  }

  /// ---------------- JSON HELPERS ----------------
  static Future<dynamic> getJson(String endpoint, {String? token}) async {
    final response = await get(endpoint, token: token);

    if (response.statusCode >= 400) {
      throw Exception('GET failed (${response.statusCode})');
    }

    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getJsonList(
    String endpoint, {
    String? token,
  }) async {
    final data = await getJson(endpoint, token: token);

    if (data == null) return [];
    if (data is List) return data;
    if (data is Map) return [data];

    throw Exception('Unexpected JSON format');
  }

  static Future<dynamic> postJson(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final response = await post(endpoint, body: body, token: token);

    if (response.statusCode >= 400) {
      throw Exception('POST failed (${response.statusCode})');
    }

    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  static Future<dynamic> putJson(
    String endpoint,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final response = await put(endpoint, body, token: token);

    if (response.statusCode >= 400) {
      throw Exception('PUT failed (${response.statusCode})');
    }

    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  /// ---------------- LOGGER ----------------
  static void _logResponse(String method, http.Response response) {
    debugPrint('🔹 $method STATUS: ${response.statusCode}');
    if (response.body.isNotEmpty) {
      debugPrint('🔹 $method BODY: ${response.body}');
    }
  }
}