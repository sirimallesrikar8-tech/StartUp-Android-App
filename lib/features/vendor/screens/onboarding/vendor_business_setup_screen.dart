import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/token_service.dart';
import '../../services/vendor_service.dart';
import '../../models/viewmodels/vendor_profile_viewmodel.dart';
import 'vendor_media_upload_screen.dart';

class VendorBusinessSetupScreen extends StatefulWidget {
  final bool isEdit;
  final Map<String, dynamic>? existingData;

  const VendorBusinessSetupScreen({
    super.key,
    this.isEdit = false,
    this.existingData,
  });

  @override
  State<VendorBusinessSetupScreen> createState() =>
      _VendorBusinessSetupScreenState();
}

class _VendorBusinessSetupScreenState
    extends State<VendorBusinessSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _businessName = TextEditingController();
  final _ownerName = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _gstin = TextEditingController();
  final _aadhaar = TextEditingController();
  final _pan = TextEditingController();

  File? _logo;
  bool _loading = false;
  bool _agreed = false;

  @override
  void initState() {
    super.initState();

    if (widget.isEdit && widget.existingData != null) {
      final d = widget.existingData!;
      _businessName.text = d['businessName'] ?? '';
      _ownerName.text = d['ownerName'] ?? '';
      _mobile.text = d['mobile'] ?? '';
      _email.text = d['email'] ?? '';
      _gstin.text = d['gstNumber'] ?? '';
      _aadhaar.text = d['aadharNumber'] ?? '';
      _pan.text = d['panOrTan'] ?? '';
      _agreed = true;
    } else {
      _loadExistingData();
    }
  }

  @override
  void dispose() {
    _businessName.dispose();
    _ownerName.dispose();
    _mobile.dispose();
    _email.dispose();
    _gstin.dispose();
    _aadhaar.dispose();
    _pan.dispose();
    super.dispose();
  }

  Future<void> _loadExistingData() async {
    final vendor = await VendorProfileViewModel.fetchVendorDetails();
    if (vendor != null && mounted) {
      setState(() {
        _businessName.text = vendor.businessName ?? '';
        _ownerName.text = vendor.name ?? '';
        _mobile.text = vendor.phone ?? '';
        _email.text = vendor.email ?? '';
        _gstin.text = vendor.gstNumber ?? '';
        _aadhaar.text = vendor.aadharNumber ?? '';
        _pan.text = vendor.panOrTan ?? '';
        _agreed = true;
      });
    }
  }

  Future<void> _pickLogo() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _logo = File(picked.path));
    }
  }

  Future<void> _submitBusinessDetails() async {
    if (!_formKey.currentState!.validate() || !_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete required fields')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final userId = await TokenService.getUserId();
      if (userId == null) throw Exception('Authentication missing');

      final success = widget.isEdit
          ? await VendorService.updateVendorDetails(
              userId: userId,
              businessName: _businessName.text.trim(),
              ownerName: _ownerName.text.trim(),
              mobile: _mobile.text.trim(),
              email: _email.text.trim(),
              gstNumber: _gstin.text.trim(),
              panOrTan: _pan.text.trim(),
              aadharNumber: _aadhaar.text.trim(),
            )
          : await VendorService.saveVendorDetails(
              businessName: _businessName.text.trim(),
              ownerName: _ownerName.text.trim(),
              mobile: _mobile.text.trim(),
              email: _email.text.trim(),
              gstNumber: _gstin.text.trim(),
              panOrTan: _pan.text.trim(),
              aadharNumber: _aadhaar.text.trim(),
            );

      if (!success) throw Exception('Failed to save details');
      if (!mounted) return;

      /// ✅ 🔒 MARK PROFILE AS COMPLETED (ONLY ON FIRST SETUP)
      if (!widget.isEdit) {
        await TokenService.setProfileCompleted(true);
      }

      /// ✅ NAVIGATION RULES
      if (widget.isEdit) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const VendorMediaUploadScreen(),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  InputDecoration _input(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5EC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.orange,
        title: Text(
          widget.isEdit ? 'Edit Business Details' : 'Business Setup',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickLogo,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.orange.shade100,
                  backgroundImage: _logo != null ? FileImage(_logo!) : null,
                  child: _logo == null
                      ? const Icon(Icons.store, size: 36)
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _businessName,
                decoration: _input('Business Name', Icons.business),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _ownerName,
                decoration: _input('Owner Name', Icons.person),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _mobile,
                decoration: _input('Mobile Number', Icons.phone),
                validator: (v) =>
                    v != null && v.length >= 10 ? null : 'Invalid',
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _email,
                decoration: _input('Email', Icons.email),
                validator: (v) =>
                    v != null && v.contains('@') ? null : 'Invalid',
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _gstin,
                decoration: _input('GSTIN', Icons.receipt),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _aadhaar,
                decoration: _input('Aadhaar', Icons.badge),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _pan,
                decoration: _input('PAN / TAN', Icons.credit_card),
              ),
              const SizedBox(height: 12),

              CheckboxListTile(
                value: _agreed,
                onChanged: (v) => setState(() => _agreed = v ?? false),
                title: const Text('I agree to Terms & Privacy Policy'),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submitBusinessDetails,
                  child: Text(
                    _loading
                        ? 'Saving...'
                        : widget.isEdit
                            ? 'Update Details'
                            : 'Continue →',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}