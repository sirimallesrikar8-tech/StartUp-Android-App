import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/profile_service.dart';
import '../utils/api_constants.dart';
import 'login_screen.dart';

class ProfilePage extends StatefulWidget {
  final int userId;
  final String userEmail;

  const ProfilePage({
    super.key,
    required this.userId,
    required this.userEmail,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  String _displayName = '';
  File? _profileImage;
  String? _profileImageUrl;
  bool _loading = true;

  int? _bookingsCount;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadStats();
  }

  // ================= LOAD PROFILE =================
  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final profile = await ProfileService.getProfile(widget.userId);

      // Use API name if available, fallback to cached, then email
      _displayName = profile?['name'] ??
          prefs.getString('userName') ??
          widget.userEmail;

      final imagePath = profile?['profilePicture'] ??
          prefs.getString('profilePicture');

      if (imagePath != null && imagePath.isNotEmpty) {
        _profileImageUrl = _resolveProfileImage(imagePath);
        await prefs.setString('profilePicture', imagePath);
      }

      // Save latest username locally
      await prefs.setString('userName', _displayName);
    } catch (e) {
      debugPrint("❌ Failed to load profile: $e");

      // Fallback to cached values if API fails
      _displayName = prefs.getString('userName') ?? widget.userEmail;
      final cachedImage = prefs.getString('profilePicture');
      if (cachedImage != null) {
        _profileImageUrl = _resolveProfileImage(cachedImage);
      }
    }

    if (!mounted) return;
    setState(() => _loading = false);
  }

  // ================= LOAD BOOKINGS COUNT =================
  Future<void> _loadStats() async {
    try {
      final bookings = await ProfileService.getUserBookingsCount(widget.userId);

      if (!mounted) return;
      setState(() {
        _bookingsCount = bookings;
      });
    } catch (e) {
      debugPrint("❌ Failed to load bookings count: $e");
      if (!mounted) return;
      setState(() {
        _bookingsCount = 0;
      });
    }
  }

  // ================= IMAGE URL =================
  String _resolveProfileImage(String path) {
    if (path.startsWith('http')) return path;
    return "${ApiConstants.baseUrl}$path";
  }

  // ================= PICK IMAGE =================
  Future<void> _pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (picked == null) return;

      final file = File(picked.path);

      if (!mounted) return;
      setState(() => _profileImage = file);

      await _uploadProfilePicture(file);
    } catch (_) {
      _showSnack("Failed to pick image");
    }
  }

  // ================= UPLOAD IMAGE =================
  Future<void> _uploadProfilePicture(File file) async {
    _showSnack("Uploading profile picture...");

    try {
      final uploadedUrl =
          await ProfileService.uploadProfilePicture(widget.userId, file);

      if (uploadedUrl != null && mounted) {
        // Update SharedPreferences immediately
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('profilePicture', uploadedUrl);

        setState(() {
          _profileImageUrl = _resolveProfileImage(uploadedUrl);
          _profileImage = null;
        });
        _showSnack("Profile picture updated");
      } else {
        _showSnack("Upload failed");
      }
    } catch (e) {
      debugPrint("❌ Upload error: $e");
      _showSnack("Upload error");
    }
  }

  // ================= LOGOUT =================
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ================= SNACKBAR =================
  void _showSnack(String msg) {
    _messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    ImageProvider? avatar;
    if (_profileImage != null) {
      avatar = FileImage(_profileImage!);
    } else if (_profileImageUrl != null) {
      avatar = NetworkImage(_profileImageUrl!);
    }

    return Scaffold(
      key: _messengerKey,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text("My Profile"),
        backgroundColor: Colors.orange,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 56,
                backgroundImage: avatar,
                backgroundColor: Colors.grey.shade400,
                child: avatar == null
                    ? const Icon(Icons.person, color: Colors.white, size: 40)
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _displayName,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.userEmail,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _statCard(_bookingsCount, "Bookings"),
              ],
            ),
            const SizedBox(height: 24),
            _actionTile(Icons.payment, "Payment Methods", () {
              _showSnack("Coming soon");
            }),
            const SizedBox(height: 8),
            _actionTile(Icons.logout, "Log Out", _logout),
          ],
        ),
      ),
    );
  }

  Widget _statCard(int? value, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 4),
          ],
        ),
        child: Column(
          children: [
            Text(
              value == null ? "--" : value.toString(),
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              label.toUpperCase(),
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 4),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
