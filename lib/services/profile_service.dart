import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_client.dart';
import '../utils/api_constants.dart';

class ProfileService {
  /// 🔹 Get user profile by userId
  /// Returns profile info + dynamic bookingsCount & reviewsCount
  static Future<Map<String, dynamic>?> getProfile(int userId) async {
    final endpoint = ApiConstants.profileById(userId);
    print("🔹 GET PROFILE REQUEST: $endpoint");

    try {
      final data = await ApiClient.getJson(endpoint);

      if (data == null) {
        print("❌ Profile response is null");
        return null;
      }

      // Backend may wrap response
      final Map<String, dynamic> user =
          (data['user'] ?? data['data'] ?? data) is Map<String, dynamic>
              ? Map<String, dynamic>.from(data['user'] ?? data['data'] ?? data)
              : {};

      // Fetch dynamic counts
      final bookingsCount = await getUserBookingsCount(userId);
      final reviewsCount = 0; // reviews count removed as per your UI

      return {
        'id': user['userId'] ?? user['id'],
        'name': user['name'] ?? user['fullName'] ?? user['username'] ?? '',
        'email': user['email'] ?? '',
        'role': user['role'] ?? 'USER',
        'profilePicture': user['profilePicture'] ?? user['profileImage'] ?? '',
        'bookingsCount': bookingsCount,
        'reviewsCount': reviewsCount,
      };
    } catch (e) {
      print("❌ Exception while fetching profile: $e");
      return null;
    }
  }

  /// 🔹 Upload profile picture
  /// Returns uploaded image URL on success
  static Future<String?> uploadProfilePicture(int userId, File image) async {
    final endpoint = ApiConstants.uploadProfilePictureById(userId);
    print("🔹 UPLOAD PROFILE REQUEST: $endpoint");

    try {
      final multipartFile = await http.MultipartFile.fromPath('file', image.path);

      final streamedResponse = await ApiClient.uploadFile(
        endpoint: endpoint,
        file: multipartFile,
      );

      final response = await http.Response.fromStream(streamedResponse);

      print("🔹 UPLOAD STATUS: ${response.statusCode}");
      print("🔹 RESPONSE BODY: ${response.body}");

      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);

      final profilePic = decoded['profilePicture'] ?? decoded['profileImage'] ?? decoded['url'];

      return profilePic is String && profilePic.isNotEmpty ? profilePic : null;
    } catch (e) {
      print("❌ Exception during upload: $e");
      return null;
    }
  }

  /// 🔹 Get user bookings count dynamically (all bookings)
  static Future<int> getUserBookingsCount(int userId) async {
    final endpoint = '/bookings/user/$userId'; // fetch all bookings
    print("🔹 GET TOTAL BOOKINGS REQUEST: $endpoint");

    try {
      final data = await ApiClient.getJsonList(endpoint);

      if (data is List) {
        return data.length; // count all bookings
      }

      return 0;
    } catch (e) {
      print("❌ Exception while fetching total bookings: $e");
      return 0;
    }
  }

  /// 🔹 Get user reviews count dynamically
  /// Always returns 0 as reviews UI removed
  static Future<int> getUserReviewsCount(int userId) async {
    return 0;
  }
}
