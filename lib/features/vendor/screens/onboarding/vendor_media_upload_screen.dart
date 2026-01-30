import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:eventallinone_app/core/services/token_service.dart';
import 'package:eventallinone_app/features/vendor/screens/vendor_home_screen.dart';
import 'package:eventallinone_app/features/vendor/services/vendor_media_service.dart';

class VendorMediaUploadScreen extends StatefulWidget {
  const VendorMediaUploadScreen({super.key});

  @override
  State<VendorMediaUploadScreen> createState() =>
      _VendorMediaUploadScreenState();
}

class _VendorMediaUploadScreenState extends State<VendorMediaUploadScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<File> _images = [];
  bool _uploading = false;

  String? _vendorId;

  @override
  void initState() {
    super.initState();
    _loadAuth();
  }

  /// LOAD ONLY VENDOR ID
  Future<void> _loadAuth() async {
    final vendorId = await TokenService.getVendorId();
    debugPrint('VENDOR ID: $vendorId');

    setState(() {
      _vendorId = vendorId?.toString();
    });
  }

  Future<void> _pickImage() async {
    final XFile? picked =
        await _picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _images.add(File(picked.path));
      });
    }
  }

  /// UPLOAD MEDIA (FIXED SYNTAX)
  Future<void> _uploadImagesToServer() async {
    if (_images.isEmpty || _vendorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing login session')),
      );
      return;
    }

    setState(() => _uploading = true);

    bool allSuccess = true;

    for (final file in _images) {
      final success = await VendorMediaService.uploadMedia(
        file: file,
        vendorId: _vendorId!,
        caption: 'VENDOR_MEDIA',
      );

      if (!success) {
        allSuccess = false;
        break;
      }
    }

    setState(() => _uploading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          allSuccess
              ? 'Media uploaded successfully'
              : 'Some uploads failed',
        ),
      ),
    );

    if (allSuccess) {
      _goToDashboard();
    }
  }

  void _goToDashboard() {
    Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(
    builder: (_) => const VendorHomeScreen(),
  ),
  (route) => false,
);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF4EC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF4EC),
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          'Upload Your Work',
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: _images.length + 1,
              itemBuilder: (context, index) {
                if (index == _images.length) {
                  return GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.5),
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.add,
                          size: 40,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  );
                }

                return ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: kIsWeb
                      ? Image.memory(
                          _images[index].readAsBytesSync(),
                          fit: BoxFit.cover,
                        )
                      : Image.file(
                          _images[index],
                          fit: BoxFit.cover,
                        ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8A3D),
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed:
                  _uploading ? null : _uploadImagesToServer,
              child: _uploading
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : const Text(
                      'Save & Continue →',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),

          TextButton(
            onPressed: _goToDashboard,
            child: const Text(
              'Skip for Now',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
