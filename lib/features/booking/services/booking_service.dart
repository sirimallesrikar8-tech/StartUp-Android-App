import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/services/token_service.dart';

class BookingService {

  // -----------------------------
  // GET VENDOR BOOKINGS
  // -----------------------------
  static Future<List<dynamic>> getVendorBookings(int vendorId) async {
    final token = await TokenService.getToken();
    if (token == null) throw Exception('Auth token missing');

    final response = await http.get(
      Uri.parse('${ApiEndpoints.vendorBookings}/$vendorId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded is List ? decoded : [];
    } else {
      throw Exception('Failed to load bookings');
    }
  }

  // -----------------------------
  // ACCEPT / REJECT BOOKING ✅ FIXED
  // -----------------------------
  static Future<bool> updateBookingStatus({
    required int bookingId,
    required String status,
  }) async {
    final token = await TokenService.getToken();
    if (token == null) return false;

    // 🔥 STATUS MUST BE QUERY PARAM
    final uri = Uri.parse(
      '${ApiEndpoints.baseUrl}/api/bookings/$bookingId/status'
      '?status=$status',
    );

    final response = await http.put(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response.statusCode == 200;
  }
}
