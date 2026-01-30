import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../core/services/token_service.dart';
import '../models/vendor_slot_model.dart';

class VendorSlotService {
  static const String baseUrl =
      'https://startup-backend-odvu.onrender.com/api';

  /// ================= GET AVAILABLE SLOTS =================
  static Future<List<VendorSlot>> getSlots({
    required int vendorId,
    required String date,
  }) async {
    final token = await TokenService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('AUTH ERROR: Token missing');
    }

    final uri = Uri.parse('$baseUrl/vendor-slots/available').replace(
      queryParameters: {
        'vendorId': vendorId.toString(),
        'date': date, // yyyy-MM-dd
      },
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('FETCH SLOT ERROR: ${response.body}');
    }

    final List list = jsonDecode(response.body);
    return list.map((e) => VendorSlot.fromJson(e)).toList();
  }

  /// ================= CREATE SLOT (✅ FINAL FIX) =================
  static Future<void> createSlot({
  required int vendorId,
  required String date,   // yyyy-MM-dd
  required String start,  // HH:mm
  required String end,    // HH:mm
}) async {
  final token = await TokenService.getToken();
  if (token == null || token.isEmpty) {
    throw Exception('AUTH ERROR: Token missing');
  }

  // 🔥 CONVERT TO ISO DATETIME (BACKEND REQUIREMENT)
  final startIso = '${date}T$start:00';
  final endIso   = '${date}T$end:00';

  final uri = Uri.parse('$baseUrl/vendor-slots/create').replace(
    queryParameters: {
      'vendorId': vendorId.toString(),
      'date': date,
      'startTime': startIso,
      'endTime': endIso,
    },
  );

  final response = await http.post(
    uri,
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    },
  );

  if (response.statusCode != 200 && response.statusCode != 201) {
    throw Exception('CREATE SLOT ERROR: ${response.body}');
  }
}


  /// ================= EDIT SLOT =================
  static Future<void> editSlot({
    required int slotId,
    required String date,
    required String start,
    required String end,
  }) async {
    final token = await TokenService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('AUTH ERROR: Token missing');
    }

    final uri = Uri.parse('$baseUrl/vendor-slots/edit/$slotId').replace(
      queryParameters: {
        'date': date,
        'startTime': start, // ISO
        'endTime': end,     // ISO
        'status': 'AVAILABLE',
      },
    );

    final response = await http.put(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('EDIT SLOT ERROR: ${response.body}');
    }
  }

  /// ================= DELETE SLOT =================
  static Future<void> deleteSlot(int slotId) async {
    final token = await TokenService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('AUTH ERROR: Token missing');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/vendor-slots/delete/$slotId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('DELETE SLOT ERROR: ${response.body}');
    }
  }
}