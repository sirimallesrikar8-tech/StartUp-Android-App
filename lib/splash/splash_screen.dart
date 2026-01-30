import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:eventallinone_app/core/services/token_service.dart';
import 'package:eventallinone_app/features/vendor/services/vendor_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    if (_navigated) return; // 🔒 HARD LOCK
    _navigated = true;

    await Future.delayed(const Duration(seconds: 2));

    final token = await TokenService.getToken();
    if (!mounted) return;

    if (token == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    // Validate token by making a test API call
    final isValidToken = await _validateToken(token);
    if (!isValidToken) {
      // Token is invalid, clear it and go to login
      await TokenService.clearAll();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    await Future.delayed(const Duration(milliseconds: 300));

    final details = await VendorService.getVendorDetails();
    if (!mounted) return;

    if (details == null) {
      Navigator.pushReplacementNamed(context, '/vendor/business-setup');
      return;
    }

    final incomplete =
        details.businessName.isEmpty ||
        details.gstNumber.isEmpty;

    if (incomplete) {
      Navigator.pushReplacementNamed(context, '/vendor/business-setup');
    } else {
      Navigator.pushReplacementNamed(context, '/vendor/profile');
    }
  }

  Future<bool> _validateToken(String token) async {
    try {
      // Make a simple API call to validate token
      final response = await http.get(
        Uri.parse('https://startup-backend-odvu.onrender.com/api/auth/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      // If network error, assume token is valid for offline use
      print('Token validation failed due to network error: $e. Assuming token is valid.');
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFFFF3E6),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.celebration, size: 80, color: Colors.orange),
            SizedBox(height: 20),
            Text(
              'EventAllInOne',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Everything for your events, all in one place',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
