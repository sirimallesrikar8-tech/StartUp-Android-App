import 'dart:convert';

import 'package:eventallinone_app/core/services/token_service.dart';
import 'package:eventallinone_app/features/vendor/models/vendor_model.dart';
import 'package:http/http.dart' as http;

class VendorProfileViewModel {
  static const String _baseUrl =
      'https://startup-backend-odvu.onrender.com';

  // ======================================================
  // EXISTING API — DO NOT TOUCH (USED ELSEWHERE)
  // ======================================================
  static Future<VendorModel?> fetchProfile() async {
    try {
      final token = await TokenService.getToken();
      final userId = await TokenService.getUserId();

      if (token == null || userId == null) {
        print('❌ fetchProfile: token or userId is null');
        return null;
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/api/auth/profile/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return VendorModel.fromJson(
          jsonDecode(response.body),
        );
      }

      print(
        '❌ fetchProfile failed: ${response.statusCode} ${response.body}',
      );
      return null;
    } catch (e) {
      print('❌ fetchProfile error: $e');
      return null;
    }
  }

  // ======================================================
  // ✅ SAFE API — FOR ABOUT / BUSINESS DETAILS
  // ======================================================
  static Future<VendorModel?> fetchVendorDetails() async {
    try {
      final token = await TokenService.getToken();
      final vendorId = await TokenService.getVendorId();
      final userId = await TokenService.getUserId();

      if (token == null) {
        print('❌ fetchVendorDetails: token is null');
        return null;
      }

      // 🔹 Prefer vendorId for basic info, userId for details
      final int? idToUse = vendorId ?? userId;
      if (idToUse == null) {
        print('❌ fetchVendorDetails: both vendorId and userId are null');
        return null;
      }

      // Fetch basic vendor info from /api/vendors/{id}
      VendorModel? basicVendor;
      if (vendorId != null) {
        final basicResponse = await http.get(
          Uri.parse('$_baseUrl/api/vendors/$vendorId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        );

        if (basicResponse.statusCode == 200) {
          basicVendor = VendorModel.fromJson(jsonDecode(basicResponse.body));
        }
      }

      // Fetch detailed vendor info from /api/vendor/details/{id}
      VendorModel? detailedVendor;
      final detailResponse = await http.get(
        Uri.parse('$_baseUrl/api/vendor/details/$idToUse'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (detailResponse.statusCode == 200) {
        detailedVendor = VendorModel.fromJson(jsonDecode(detailResponse.body));
      }

      // Merge the data: prefer detailed over basic
      if (detailedVendor != null) {
        return VendorModel(
          businessName: detailedVendor.businessName ?? basicVendor?.businessName,
          name: detailedVendor.name ?? basicVendor?.name,
          phone: detailedVendor.phone ?? basicVendor?.phone,
          email: detailedVendor.email ?? basicVendor?.email,
          category: basicVendor?.category ?? detailedVendor.category,
          location: basicVendor?.location ?? detailedVendor.location,
          gstNumber: detailedVendor.gstNumber,
          aadharNumber: detailedVendor.aadharNumber,
          panOrTan: detailedVendor.panOrTan,
        );
      } else if (basicVendor != null) {
        return basicVendor;
      }

      print('❌ fetchVendorDetails: No data from either API');
      return null;
    } catch (e) {
      print('❌ fetchVendorDetails error: $e');
      return null;
    }
  }
}