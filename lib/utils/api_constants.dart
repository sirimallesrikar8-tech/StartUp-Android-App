class ApiConstants {
  /// Base URL (already contains /api)
  static const String baseUrl =
      "https://startup-backend-odvu.onrender.com/api";

  /// ---------------- AUTH ----------------
  static const String signup = "/auth/register";
  static const String login = "/auth/login";
  static const String profile = "/auth/profile";
  static const String uploadProfilePicture = "/auth/upload-profile-picture";

  /// ---------------- VENDORS (CORRECT APIs) ----------------
  static const String vendors = "/vendors";
  static const String vendorsSearchByName = "/vendors/search/name";
  static const String vendorsSearchByLocation = "/vendors/search/location";

  /// ---------------- URL HELPERS ----------------
  static String url(String path) => "$baseUrl$path";

  static String profileById(int userId) => "$baseUrl$profile/$userId";

  static String uploadProfilePictureById(int userId) =>
      "$baseUrl$uploadProfilePicture/$userId";
}
