import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'package:eventallinone_app/core/services/token_service.dart';

class VendorAuthApi {
  static const String baseUrl =
      "https://startup-backend-odvu.onrender.com";

  // 🔐 LOGIN (SAFE + FIXED)
  static Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final token = data["token"];
        final userId = data["userId"];
        final vendorId = data["vendorId"]; // can be null for new vendor

        if (token == null || userId == null) {
          print("❌ LOGIN FAILED: token or userId missing");
          return false;
        }

        // ✅ SAVE AUTH STATE
        await TokenService.saveToken(token);
        await TokenService.saveUserId(userId);

        if (vendorId != null) {
          await TokenService.saveVendorId(vendorId);
        }

        // 🧪 DEBUG (safe)
        print("✅ LOGIN SUCCESS");
        print("TOKEN: $token");
        print("USER ID: $userId");
        print("VENDOR ID: $vendorId");

        return true;
      }

      print("❌ LOGIN FAILED: ${response.statusCode}");
      return false;
    } catch (e) {
      print("❌ LOGIN ERROR: $e");
      return false;
    }
  }

  // 📝 SIGNUP (UNCHANGED)
  static Future<bool> register(Map<String, dynamic> payload) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      return response.statusCode == 200 ||
          response.statusCode == 201;
    } catch (e) {
      print("❌ SIGNUP ERROR: $e");
      return false;
    }
  }
}

/// ✅ BUSINESS LOGO / PROFILE PICTURE UPLOAD
class AuthService {
  static Future<bool> uploadBusinessLogo({
    required File file,
    required int userId,
  }) async {
    try {
      final token = await TokenService.getToken();

      if (token == null) {
        print("❌ TOKEN IS NULL – USER NOT LOGGED IN");
        return false;
      }

      final uri = Uri.parse(
        '$VendorAuthApi.baseUrl/api/auth/upload-profile-picture/$userId',
      );

      final request = http.MultipartRequest('POST', uri);

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print('📸 PROFILE UPLOAD STATUS: ${response.statusCode}');
      print('📸 PROFILE UPLOAD RESPONSE: $responseBody');

      return response.statusCode == 200;
    } catch (e) {
      print("❌ PROFILE UPLOAD ERROR: $e");
      return false;
    }
  }
}
