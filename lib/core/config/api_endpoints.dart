class ApiEndpoints {
  static const String baseUrl =
      'https://startup-backend-odvu.onrender.com';

  // AUTH
  static const String login = '$baseUrl/api/auth/login';
  static const String register = '$baseUrl/api/auth/register';

  // VENDOR
  static const String vendors = '$baseUrl/api/vendors';
  static const String vendorDetails =
      '$baseUrl/api/vendor/details';
  static const String vendorBookings =
    '$baseUrl/api/bookings/vendor';
}