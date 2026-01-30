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
    if (_navigated) return;
    _navigated = true;

    await Future.delayed(const Duration(seconds: 2));

    final token = await TokenService.getToken();
    if (!mounted) return;

    /// 1️⃣ NOT LOGGED IN
    if (token == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    /// 2️⃣ VALIDATE TOKEN
    final isValid = await _validateToken(token);
    if (!isValid) {
      await TokenService.clearAll();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    /// 3️⃣ PROFILE ALREADY COMPLETED (🔥 MAIN FIX)
    final isProfileDone = await TokenService.isProfileCompleted();
    if (isProfileDone) {
      Navigator.pushReplacementNamed(context, '/vendor/home');
      return;
    }

    /// 4️⃣ FIRST TIME ONLY → BACKEND CHECK
    final details = await VendorService.getVendorDetails();
    if (!mounted) return;

    final completed =
        details != null &&
        details.businessName.isNotEmpty &&
        details.gstNumber.isNotEmpty;

    if (completed) {
      await TokenService.setProfileCompleted(true);
      Navigator.pushReplacementNamed(context, '/vendor/home');
    } else {
      Navigator.pushReplacementNamed(context, '/vendor/business-setup');
    }
  }

  Future<bool> _validateToken(String token) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://startup-backend-odvu.onrender.com/api/auth/profile',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      return response.statusCode == 200;
    } catch (_) {
      // Offline safe fallback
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
