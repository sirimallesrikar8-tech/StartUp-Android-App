import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_endpoints.dart';
import '../../../core/services/token_service.dart';
import '../../auth/models/signup_request.dart';

class AuthService {

  // 🔐 LOGIN (UNCHANGED)
  static Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      debugPrint("LOGIN STATUS: ${response.statusCode}");
      debugPrint("LOGIN BODY: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await TokenService.saveToken(data['token']);
        if (data['vendorId'] != null) {
          await TokenService.saveVendorId(data['vendorId']);
        }
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("LOGIN ERROR: $e");
      return false;
    }
  }

  // 📝 SIGNUP (CORRECT & SAFE)
  static Future<bool> signup(SignupRequest request) async {
    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      );

      debugPrint("SIGNUP STATUS: ${response.statusCode}");
      debugPrint("SIGNUP BODY: ${response.body}");

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint("SIGNUP ERROR: $e");
      return false;
    }
  }
}
