import 'dart:convert';
import 'package:intl/intl.dart';
import '../utils/api_client.dart';

class VendorService {
  // ================= FETCH VENDORS =================
  static Future<List<Map<String, dynamic>>> fetchVendors({
    String? name,
    String? location,
  }) async {
    String endpoint;

    if (name != null && name.trim().isNotEmpty) {
      endpoint = '/vendors/search/name?name=${Uri.encodeComponent(name)}';
    } else if (location != null && location.trim().isNotEmpty) {
      endpoint =
          '/vendors/search/location?location=${Uri.encodeComponent(location)}';
    } else {
      endpoint = '/vendors';
    }

    try {
      final response = await ApiClient.get(endpoint);
      final decoded = jsonDecode(response.body);

      final List vendorList = decoded is List
          ? decoded
          : decoded['data'] ?? decoded['content'] ?? [];

      return vendorList.whereType<Map>().map<Map<String, dynamic>>((v) {
        final List reviews = v['reviews'] is List ? v['reviews'] : [];

        return {
          'id': v['id'],
          'businessName': v['businessName'] ?? v['name'] ?? '',
          'category': v['category'] ?? '',
          'location': v['location'] ?? '',
          'phone': v['phone'] ?? '',
          'email': v['email'] ?? '',
          'profileImage': v['profileImage'] ?? '',
          'rating': _calculateRating(reviews),
          'reviews': reviews,
        };
      }).toList();
    } catch (e) {
      print('❌ fetchVendors error: $e');
      return [];
    }
  }

  // ================= AVAILABLE SLOTS =================
  static Future<List<Map<String, dynamic>>> getAvailableSlots(
      int vendorId, DateTime date) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final endpoint = '/vendor-slots/available?vendorId=$vendorId&date=$dateStr';

    try {
      final response = await ApiClient.get(endpoint);
      final decoded = jsonDecode(response.body);

      final List slotList = decoded is List ? decoded : decoded['data'] ?? [];
      final now = DateTime.now();

      return slotList.whereType<Map>().map<Map<String, dynamic>>((s) {
        final start = DateTime.tryParse(s['startTime'] ?? '');
        final end = DateTime.tryParse(s['endTime'] ?? '');

        if (start == null || end == null) return {};

        String status = (s['status'] ?? 'AVAILABLE').toUpperCase();
        if (start.isBefore(now) && status == 'AVAILABLE') status = 'BOOKED';

        return {
          'id': s['id'],
          'startDateTime': start,
          'endDateTime': end,
          'status': status,
          'price': s['price'] ?? 0,
        };
      }).where((e) => e.isNotEmpty).toList();
    } catch (e) {
      print('❌ getAvailableSlots error: $e');
      return [];
    }
  }

  // ================= BOOK SLOT =================
  static Future<Map<String, dynamic>> bookSlot({
    required int userId,
    required int slotId,
  }) async {
    final endpoint = '/bookings/book-slot?userId=$userId&slotId=$slotId';

    try {
      // Using postJson for automatic JSON parsing and error handling
      final response = await ApiClient.postJson(endpoint, body: {});
      return response is Map<String, dynamic> ? response : {};
    } catch (e) {
      print('❌ bookSlot error: $e');
      rethrow;
    }
  }

  // ================= USER BOOKINGS =================
  static Future<List<Map<String, dynamic>>> getUserBookings(int userId) async {
    try {
      final response = await ApiClient.get('/bookings/user/$userId');
      final decoded = jsonDecode(response.body);

      final List bookingList =
          decoded is List ? decoded : decoded['data'] ?? [];

      return bookingList.whereType<Map>().map<Map<String, dynamic>>((b) {
        DateTime? slotDateTime;
        if (b['slotDate'] != null && b['slotStartTime'] != null) {
          slotDateTime = DateTime.tryParse(
              '${b['slotDate']} ${b['slotStartTime']}');
        }

        return {
          'bookingId': b['bookingId'],
          'vendorName': b['vendorName'] ?? '',
          'slotDate': b['slotDate'], // yyyy-MM-dd
          'slotStartTime': b['slotStartTime'], // HH:mm
          'slotEndTime': b['slotEndTime'], // HH:mm
          'slotDateTime': slotDateTime,
          'status': (b['status'] ?? 'PENDING').toUpperCase(),
          'bookingTime': b['bookingTime'],
        };
      }).toList();
    } catch (e) {
      print('❌ getUserBookings error: $e');
      return [];
    }
  }

  // ================= VENDOR BOOKINGS =================
  static Future<List<Map<String, dynamic>>> getBookedSlots(int vendorId) async {
    try {
      final response = await ApiClient.get('/bookings/vendor/$vendorId');
      final decoded = jsonDecode(response.body);

      final List bookingList =
          decoded is List ? decoded : decoded['data'] ?? [];

      return bookingList.whereType<Map>().map<Map<String, dynamic>>((b) {
        DateTime? slotDateTime;
        if (b['slotDate'] != null && b['slotStartTime'] != null) {
          slotDateTime = DateTime.tryParse(
              '${b['slotDate']} ${b['slotStartTime']}');
        }

        return {
          'bookingId': b['bookingId'],
          'userId': b['userId'],
          'userName': b['userName'],
          'slotId': b['slotId'],
          'slotDate': b['slotDate'],
          'slotStartTime': b['slotStartTime'],
          'slotEndTime': b['slotEndTime'],
          'slotDateTime': slotDateTime,
          'vendorName': b['vendorName'],
          'status': (b['status'] ?? 'PENDING').toUpperCase(),
          'bookingTime': b['bookingTime'],
        };
      }).toList();
    } catch (e) {
      print('❌ getBookedSlots error: $e');
      return [];
    }
  }

  // ================= REVIEWS =================
  static Future<List<Map<String, dynamic>>> getVendorReviews(int vendorId) async {
    try {
      final response = await ApiClient.get('/vendors/$vendorId/reviews');
      final decoded = jsonDecode(response.body);

      final List reviewList =
          decoded is List ? decoded : decoded['reviews'] ?? decoded['data'] ?? [];

      return reviewList
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (e) {
      print('❌ getVendorReviews error: $e');
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getReviews(int vendorId) {
    return getVendorReviews(vendorId);
  }

  // ================= RATING =================
  static double _calculateRating(List reviews) {
    if (reviews.isEmpty) return 0.0;
    double sum = 0;
    int count = 0;

    for (final r in reviews) {
      if (r is Map && r['rating'] is num) {
        sum += (r['rating'] as num).toDouble();
        count++;
      }
    }

    if (count == 0) return 0.0;

    // Round to 1 decimal place
    return double.parse((sum / count).toStringAsFixed(1));
  }
}
