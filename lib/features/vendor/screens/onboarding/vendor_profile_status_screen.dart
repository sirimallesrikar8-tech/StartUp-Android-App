import 'package:flutter/material.dart';
import '../../../../core/services/token_service.dart';

class VendorProfileStatusScreen extends StatelessWidget {
  const VendorProfileStatusScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await TokenService.clearAll();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Profile Status',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.hourglass_top,
                size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Your profile is under review',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'We will notify you once it is approved.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => _logout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
              ),
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
