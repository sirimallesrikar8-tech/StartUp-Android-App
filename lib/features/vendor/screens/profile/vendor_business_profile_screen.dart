import 'package:flutter/material.dart';
import 'package:eventallinone_app/features/vendor/models/vendor_model.dart';
import 'package:eventallinone_app/features/vendor/models/viewmodels/vendor_profile_viewmodel.dart';

class VendorBusinessProfileScreen extends StatefulWidget {
  const VendorBusinessProfileScreen({super.key});

  @override
  State<VendorBusinessProfileScreen> createState() =>
      _VendorBusinessProfileScreenState();
}

class _VendorBusinessProfileScreenState
    extends State<VendorBusinessProfileScreen> {
  VendorModel? vendor;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadVendorDetails();
  }

  Future<void> _loadVendorDetails() async {
    final result = await VendorProfileViewModel.fetchVendorDetails();
    if (!mounted) return;

    setState(() {
      vendor = result;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFFCF7),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (vendor == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFFCF7),
        body: Center(child: Text('No business details found')),
      );
    }

    final v = vendor!; // ✅ safe local reference

    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF7),
      appBar: AppBar(
        title: const Text('Business Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _profileHeader(v),
            const SizedBox(height: 16),
            _contactCard(v),
            const SizedBox(height: 16),
            _categoryCard(v),
            const SizedBox(height: 16),
            _complianceCard(v),
            const SizedBox(height: 20),
            _requestUpdateButton(),
          ],
        ),
      ),
    );
  }

  // ================= UI SECTIONS =================

  Widget _profileHeader(VendorModel v) {
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: Colors.teal.shade700,
          child: const Icon(Icons.store, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 12),
        Text(
          v.businessName ?? '-',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Verified Partner since 2023',
          style: TextStyle(color: Colors.black54),
        ),
      ],
    );
  }

  Widget _contactCard(VendorModel v) {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('OWNER NAME'),
          _value(v.name ?? '-'),
          const SizedBox(height: 12),

          _label('MOBILE NUMBER'),
          Row(
            children: [
              Text(v.phone ?? '-'),
              const SizedBox(width: 8),
              _verifiedBadge(),
            ],
          ),
          const SizedBox(height: 12),

          _label('EMAIL ADDRESS'),
          _value(v.email ?? '-'),
        ],
      ),
    );
  }

  Widget _categoryCard(VendorModel v) {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('CATEGORY'),
          Wrap(
            spacing: 8,
            children: [
              _chip(v.category ?? 'N/A'),
            ],
          ),
          const SizedBox(height: 12),

          _label('SERVICE AREAS'),
          _value(v.location ?? '-'),
        ],
      ),
    );
  }

  Widget _complianceCard(VendorModel v) {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.description, color: Colors.orange),
              SizedBox(width: 8),
              Text(
                'Compliance & KYC',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _label('GSTIN'),
          _value(v.gstNumber ?? '-'),
          const SizedBox(height: 12),

          _label('AADHAAR NUMBER'),
          _value(v.aadharNumber ?? '-'),
          const SizedBox(height: 12),

          _label('PAN / TAN NUMBER'),
          _value(v.panOrTan ?? '-'),
        ],
      ),
    );
  }

  Widget _requestUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.edit),
        label: const Text('Request Profile Update'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // ================= SMALL WIDGETS =================

  Widget _card(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.black54,
        ),
      );

  Widget _value(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      );

  Widget _chip(String text) {
    return Chip(
      label: Text(text),
      backgroundColor: Colors.orange.shade50,
      labelStyle: const TextStyle(color: Colors.orange),
    );
  }

  Widget _verifiedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'VERIFIED',
        style: TextStyle(
          color: Colors.green,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}