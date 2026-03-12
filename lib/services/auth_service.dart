import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../utils/api_client.dart';
import '../utils/api_constants.dart';
import '../utils/token_storage.dart';

class AuthService {
  /// ---------------- SIGNUP ----------------
  static Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
    String role = "USER",
  }) async {
    try {
      debugPrint("🔹 SIGNUP REQUEST");
      debugPrint(
        "Payload: name=$name, email=$email, phone=$phone, role=$role",
      );

      final response = await ApiClient.post(
        ApiConstants.signup,
        body: {
          "name": name,
          "email": email,
          "phone": phone,
          "password": password,
          "role": role,
        },
      );

      debugPrint("🔹 SIGNUP STATUS: ${response.statusCode}");
      debugPrint("🔹 SIGNUP BODY: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        /// 🔹 SAVE TOKEN AND USER INFO
        if (data["token"] != null) {
          await TokenStorage.saveToken(data["token"]);
          debugPrint("🔹 SIGNUP TOKEN SAVED");
        }

        if (data["user"] != null) {
          await TokenStorage.saveUserId(data["user"]["id"]);
          await TokenStorage.saveUserEmail(data["user"]["email"]);
          debugPrint("🔹 SIGNUP USER INFO SAVED");
        }

        return {
          "success": true,
          "data": data,
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Signup failed",
        };
      }
    } catch (e, stackTrace) {
      debugPrint("❌ SIGNUP ERROR: $e");
      debugPrint("❌ STACK TRACE: $stackTrace");
      return {
        "success": false,
        "message": "Signup failed. Please try again.",
      };
    }
  }

  /// ---------------- LOGIN ----------------
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint("🔹 LOGIN REQUEST");
      debugPrint("Email: $email");

      final response = await ApiClient.post(
        ApiConstants.login,
        body: {
          "email": email,
          "password": password,
        },
      );

      debugPrint("🔹 LOGIN STATUS: ${response.statusCode}");
      debugPrint("🔹 LOGIN BODY: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        /// 🔹 SAVE TOKEN AND USER INFO
        if (data["token"] != null) {
          await TokenStorage.saveToken(data["token"]);
          debugPrint("🔹 LOGIN TOKEN SAVED");
        }

        if (data["user"] != null) {
          await TokenStorage.saveUserId(data["user"]["id"]);
          await TokenStorage.saveUserEmail(data["user"]["email"]);
          debugPrint("🔹 LOGIN USER INFO SAVED");
        }

        return {
          "success": true,
          "data": data,
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Login failed",
        };
      }
    } catch (e, stackTrace) {
      debugPrint("❌ LOGIN ERROR: $e");
      debugPrint("❌ STACK TRACE: $stackTrace");
      return {
        "success": false,
        "message": "Login failed. Please try again.",
      };
    }
  }
}