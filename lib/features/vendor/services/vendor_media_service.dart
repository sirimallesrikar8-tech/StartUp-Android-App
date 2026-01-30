import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class VendorMediaService {
  static const String baseUrl =
      "https://startup-backend-odvu.onrender.com";

  /// ----------------------------------
  /// ✅ UPLOAD VENDOR MEDIA
  /// ----------------------------------
  static Future<bool> uploadMedia({
    required File file,
    required String vendorId,
    required String caption,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      if (token == null) {
        print("❌ TOKEN IS NULL – USER NOT LOGGED IN");
        return false;
      }

      final uri = Uri.parse(
        "$baseUrl/api/vendor-media/upload"
        "?vendorId=$vendorId&caption=$caption",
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
        ),
      );

      final response = await request.send();

      print("MEDIA UPLOAD STATUS: ${response.statusCode}");

      return response.statusCode == 200 ||
          response.statusCode == 201;
    } catch (e) {
      print("MEDIA UPLOAD ERROR: $e");
      return false;
    }
  }

  /// ----------------------------------
  /// ❌ DELETE PORTFOLIO IMAGE
  /// ----------------------------------
  static Future<bool> deleteMedia({
    required int mediaId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      if (token == null) {
        print("❌ TOKEN IS NULL – USER NOT LOGGED IN");
        return false;
      }

      final response = await http.delete(
        Uri.parse("$baseUrl/api/vendor-media/$mediaId"),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print("MEDIA DELETE STATUS: ${response.statusCode}");

      return response.statusCode == 200;
    } catch (e) {
      print("MEDIA DELETE ERROR: $e");
      return false;
    }
  }
}
