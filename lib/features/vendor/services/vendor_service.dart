import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../core/config/api_endpoints.dart';
import '../../../core/services/token_service.dart';
import '../models/vendor_details_model.dart';

class VendorService {
  // --------------------------------------------------
  // STEP 1: CREATE VENDOR (BASIC)
  // --------------------------------------------------
  static Future<bool> createVendor({
    required String businessName,
    required String category,
    required String location,
  }) async {
    final token = await TokenService.getToken();
    if (token == null) return false;

    final response = await http.post(
      Uri.parse(ApiEndpoints.vendors),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "businessName": businessName,
        "category": category,
        "location": location,
      }),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }

  // --------------------------------------------------
  // STEP 2: SAVE VENDOR DETAILS (FIRST TIME)
  // --------------------------------------------------
  static Future<bool> saveVendorDetails({
    required String businessName,
    required String ownerName,
    required String mobile,
    required String email,
    required String gstNumber,
    required String panOrTan,
    required String aadharNumber,
  }) async {
    final token = await TokenService.getToken();
    final userId = await TokenService.getUserId();

    if (token == null || userId == null) return false;

    final response = await http.post(
      Uri.parse('${ApiEndpoints.vendorDetails}/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "businessName": businessName,
        "ownerName": ownerName,
        "mobile": mobile,
        "email": email,
        "gstNumber": gstNumber,
        "panOrTan": panOrTan,
        "aadharNumber": aadharNumber,
      }),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }

  // --------------------------------------------------
  // STEP 3: UPDATE VENDOR DETAILS (EDIT MODE)
  // --------------------------------------------------
  static Future<bool> updateVendorDetails({
    required int userId,
    required String businessName,
    required String ownerName,
    required String mobile,
    required String email,
    required String gstNumber,
    required String panOrTan,
    required String aadharNumber,
  }) async {
    final token = await TokenService.getToken();
    if (token == null) return false;

    final response = await http.put(
      Uri.parse('${ApiEndpoints.vendorDetails}/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "businessName": businessName,
        "ownerName": ownerName,
        "mobile": mobile,
        "email": email,
        "gstNumber": gstNumber,
        "panOrTan": panOrTan,
        "aadharNumber": aadharNumber,
      }),
    );

    return response.statusCode == 200;
  }

  // --------------------------------------------------
  // GET VENDOR DETAILS
  // --------------------------------------------------
  static Future<VendorDetailsModel?> getVendorDetails() async {
    final token = await TokenService.getToken();
    final userId = await TokenService.getUserId();

    if (token == null || userId == null) return null;

    final response = await http.get(
      Uri.parse('${ApiEndpoints.vendorDetails}/$userId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return VendorDetailsModel.fromJson(
        jsonDecode(response.body),
      );
    }

    return null;
  }
}