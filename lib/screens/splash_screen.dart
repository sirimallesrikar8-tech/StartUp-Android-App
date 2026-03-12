import 'dart:async';
import 'package:flutter/material.dart';
import 'welcome_screen.dart';
import 'main_nav.dart';
import '../utils/token_storage.dart';
import '../utils/api_client.dart'; // For API calls

/// Callback type for splash completion
typedef SplashCompletedCallback = void Function();

class SplashScreen extends StatefulWidget {
  /// Called when splash animation finishes
  final SplashCompletedCallback? onCompleted;

  const SplashScreen({super.key, this.onCompleted});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _bounce;
  late final AnimationController _progressController;

  bool _showLogo = false;
  bool _showText = false;
  bool _showProgress = false;

  static const Color primaryOrange = Color(0xFFF97316);
  static const Color darkNavy = Color(0xFF1E293B);
  static const Color creamBg = Color(0xFFFFFBF7);

  @override
  void initState() {
    super.initState();

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _bounce = Tween(begin: 0.85, end: 1.05).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeOutBack),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _onSplashCompleted();
      }
    });

    _startSequence();
  }

  Future<void> _startSequence() async {
    try {
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      setState(() => _showLogo = true);
      _bounceController.forward();

      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() => _showText = true);

      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      setState(() => _showProgress = true);
      _progressController.forward();
    } catch (e) {
      debugPrint("❌ Splash sequence error: $e");
      if (mounted) {
        Future.delayed(const Duration(seconds: 1), _onSplashCompleted);
      }
    }
  }

  /// ✅ AUTH-AWARE NAVIGATION (FIXED SESSION RESTORE)
  Future<void> _onSplashCompleted() async {
    if (!mounted) return;

    // Allow external override if provided
    if (widget.onCompleted != null) {
      widget.onCompleted!();
      return;
    }

    final token = await TokenStorage.getToken();
    final userId = await TokenStorage.getUserId();
    final email = await TokenStorage.getUserEmail();

    if (token != null && token.isNotEmpty && userId != null) {
      // ✅ Logged-in user: fetch full profile data safely
      Map<String, dynamic>? profileData;
      try {
        profileData = await _fetchUserProfile(token);
      } catch (e) {
        debugPrint("❌ Failed to fetch profile: $e");
      }

      // Navigate to MainShell with restored data
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainShell(
            userId: userId,
            userEmail: email ?? '',
            userLocation: profileData?['location'] ?? '',
          ),
        ),
      );
    } else {
      // ❌ Not logged in → go to welcome screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    }
  }

  /// Fetch user profile from API using token safely
  Future<Map<String, dynamic>?> _fetchUserProfile(String token) async {
    try {
      final data = await ApiClient.getJson('/user/profile', token: token);

      // Ensure we get a Map<String, dynamic>
      if (data != null && data is Map<String, dynamic>) {
        return data;
      } else {
        debugPrint("❌ Unexpected profile format: $data");
        return null;
      }
    } catch (e) {
      debugPrint("❌ API error fetching user profile: $e");
      return null;
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1,
            colors: [creamBg, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),

              /// LOGO
              AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _showLogo ? 1 : 0,
                child: ScaleTransition(
                  scale: _bounce,
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      border:
                          Border.all(color: primaryOrange.withOpacity(.15)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.08),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.celebration,
                      size: 64,
                      color: primaryOrange,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              /// TEXT
              AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: _showText ? 1 : 0,
                child: Column(
                  children: [
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          TextSpan(
                            text: "Event",
                            style: TextStyle(color: darkNavy),
                          ),
                          TextSpan(
                            text: "AllInOne",
                            style: TextStyle(color: primaryOrange),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Plan your perfect event",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              /// PROGRESS BAR
              AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _showProgress ? 1 : 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedBuilder(
                      animation: _progressController,
                      builder: (_, __) {
                        return LinearProgressIndicator(
                          value: _progressController.value,
                          minHeight: 6,
                          backgroundColor: Colors.grey.shade200,
                          valueColor:
                              const AlwaysStoppedAnimation(primaryOrange),
                        );
                      },
                    ),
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