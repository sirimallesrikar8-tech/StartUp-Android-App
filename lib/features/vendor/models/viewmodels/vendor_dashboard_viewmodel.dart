import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/services/token_service.dart';
import '../vendor_model.dart';

class VendorDashboardViewModel extends ChangeNotifier {
  bool loading = true;

  String businessName = "";
  String category = "";
  String city = "";

  double totalEarnings = 0;
  int recentBookings = 0;
  int reviewCount = 0;
  double rating = 0.0;

  /// ✅ PROFILE IMAGE
  String? profileImage;

  /// ✅ PORTFOLIO
  List<Map<String, dynamic>> portfolioImages = [];

  /// ✅ VENDOR DETAILS
  Map<String, dynamic>? vendorDetails;

  /// ✅ VENDOR MODEL (MERGED)
  VendorModel? vendor;

  /// ✅ REVIEWS
  List<dynamic> reviews = [];

  // -----------------------------
  // LOAD DASHBOARD
  // -----------------------------
  Future<void> loadDashboard() async {
    loading = true;
    notifyListeners();

    await Future.wait([
      _fetchProfileImage(),
      _fetchVendorBasicInfo(),
      _fetchVendorDetails(),
      _fetchVendorMedia(),
      _fetchVendorStats(),
      _fetchBookings(),
      fetchVendorReviews(),
    ]);

    loading = false;
    notifyListeners();
  }

  // -----------------------------
  // HEADERS
  // -----------------------------
  Future<Map<String, String>> _headers() async {
    final token = await TokenService.getToken();
    return {
      'Authorization': 'Bearer $token',
    };
  }

  // -----------------------------
  // PROFILE IMAGE ✅ FIXED
  // -----------------------------
  Future<void> _fetchProfileImage() async {
    final userId = await TokenService.getUserId();
    if (userId == null) return;

    final res = await http.get(
      Uri.parse("${ApiEndpoints.baseUrl}/api/auth/profile/$userId"),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);

      final image = data['profilePicture'];
      if (image != null && image.toString().isNotEmpty) {
        profileImage = image;
        notifyListeners(); // ✅ IMPORTANT
      }
    }
  }

  // -----------------------------
  // BASIC INFO
  // -----------------------------
  Future<void> _fetchVendorBasicInfo() async {
    final vendorId = await TokenService.getVendorId();
    if (vendorId == null) return;

    final res = await http.get(
      Uri.parse("${ApiEndpoints.vendors}/$vendorId"),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final basicVendor = VendorModel.fromJson(data);
      
      // Update individual fields for backward compatibility
      businessName = basicVendor.businessName ?? "";
      category = basicVendor.category ?? "";
      city = basicVendor.location ?? "";
      
      // Merge with existing vendor if exists
      if (vendor != null) {
        vendor = VendorModel(
          businessName: basicVendor.businessName ?? vendor!.businessName,
          name: basicVendor.name ?? vendor!.name,
          phone: basicVendor.phone ?? vendor!.phone,
          email: basicVendor.email ?? vendor!.email,
          category: basicVendor.category ?? vendor!.category,
          location: basicVendor.location ?? vendor!.location,
          gstNumber: vendor!.gstNumber,
          aadharNumber: vendor!.aadharNumber,
          panOrTan: vendor!.panOrTan,
        );
      } else {
        vendor = basicVendor;
      }
    }
  }

  // -----------------------------
  // GST / PAN / AADHAAR
  // -----------------------------
  Future<void> _fetchVendorDetails() async {
    final userId = await TokenService.getUserId();
    if (userId == null) return;

    final res = await http.get(
      Uri.parse("${ApiEndpoints.vendorDetails}/$userId"),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      vendorDetails = jsonDecode(res.body);
      final detailedVendor = VendorModel.fromJson(vendorDetails!);
      
      // Merge with existing vendor if exists
      if (vendor != null) {
        vendor = VendorModel(
          businessName: vendor!.businessName ?? detailedVendor.businessName,
          name: vendor!.name ?? detailedVendor.name,
          phone: vendor!.phone ?? detailedVendor.phone,
          email: vendor!.email ?? detailedVendor.email,
          category: vendor!.category ?? detailedVendor.category,
          location: vendor!.location ?? detailedVendor.location,
          gstNumber: detailedVendor.gstNumber,
          aadharNumber: detailedVendor.aadharNumber,
          panOrTan: detailedVendor.panOrTan,
        );
      } else {
        vendor = detailedVendor;
      }
    }
  }

  // -----------------------------
  // PORTFOLIO
  // -----------------------------
  Future<void> _fetchVendorMedia() async {
    final vendorId = await TokenService.getVendorId();
    if (vendorId == null) return;

    final res = await http.get(
      Uri.parse("${ApiEndpoints.baseUrl}/api/vendor-media/vendor/$vendorId"),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;

      portfolioImages = list
          .where((e) => e['imageUrl'] != null)
          .map((e) => {
                'id': e['id'],
                'url': e['imageUrl'],
              })
          .toList();
    }
  }

  // -----------------------------
  // REVIEWS & RATING
  // -----------------------------
  Future<void> _fetchVendorStats() async {
    final vendorId = await TokenService.getVendorId();
    if (vendorId == null) return;

    final reviewsRes = await http.get(
      Uri.parse("${ApiEndpoints.vendors}/$vendorId/reviews"),
      headers: await _headers(),
    );

    final ratingRes = await http.get(
      Uri.parse("${ApiEndpoints.vendors}/$vendorId/rating"),
      headers: await _headers(),
    );

    if (reviewsRes.statusCode == 200) {
      reviewCount = (jsonDecode(reviewsRes.body) as List).length;
    }

    if (ratingRes.statusCode == 200) {
      rating = double.tryParse(ratingRes.body.toString()) ?? 0.0;
    }
  }

  // -----------------------------
  // FETCH REVIEWS LIST
  // -----------------------------
  Future<void> fetchVendorReviews() async {
    final vendorId = await TokenService.getVendorId();
    if (vendorId == null) return;

    final res = await http.get(
      Uri.parse("${ApiEndpoints.vendors}/$vendorId/reviews"),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is List) reviews = decoded;
    }
  }

  // -----------------------------
  // BOOKINGS
  // -----------------------------
  Future<void> _fetchBookings() async {
    final vendorId = await TokenService.getVendorId();
    if (vendorId == null) return;

    final res = await http.get(
      Uri.parse("${ApiEndpoints.baseUrl}/api/bookings/vendor/$vendorId"),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      recentBookings = list.length;
      totalEarnings = 0;
    }
  }
}