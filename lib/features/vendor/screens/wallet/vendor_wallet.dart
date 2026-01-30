import 'package:flutter/material.dart';

class VendorWalletScreen extends StatelessWidget {
  const VendorWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
        backgroundColor: Colors.orange,
      ),
      body: const Center(
        child: Text(
          'Wallet / Payments Screen',
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
