import 'package:shared_preferences/shared_preferences.dart';

class TokenService {
  static const _tokenKey = 'token';
  static const _vendorIdKey = 'vendorId';
  static const _userIdKey = 'userId';

  // 🔐 NEW KEY (BUSINESS PROFILE COMPLETION)
  static const _profileCompletedKey = 'profileCompleted';

  /// ================= SAVE METHODS =================

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> saveVendorId(int vendorId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_vendorIdKey, vendorId);
  }

  static Future<void> saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, userId);
  }

  /// ✅ MARK BUSINESS PROFILE COMPLETED (CALL ONLY ON SUCCESS)
  static Future<void> setProfileCompleted(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_profileCompletedKey, value);
  }

  /// ================= GET METHODS =================

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<int?> getVendorId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_vendorIdKey);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  /// ✅ CHECK LOGIN STATUS
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_tokenKey);
  }

  /// ✅ CHECK BUSINESS PROFILE STATUS
  static Future<bool> isProfileCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_profileCompletedKey) ?? false;
  }

  /// ================= LOGOUT =================

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_vendorIdKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_profileCompletedKey);
  }
}