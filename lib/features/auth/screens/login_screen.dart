import 'package:flutter/material.dart';
import 'package:eventallinone_app/features/services/vendor_auth_api.dart';
import 'package:eventallinone_app/features/vendor/screens/onboarding/vendor_business_setup_screen.dart';
import 'package:eventallinone_app/features/vendor/models/viewmodels/vendor_profile_viewmodel.dart';
import 'package:eventallinone_app/core/services/token_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> _login() async {
    setState(() => isLoading = true);

    final success = await VendorAuthApi.login(
      emailController.text.trim(),
      passwordController.text.trim(),
    );

    if (!mounted) return;
    setState(() => isLoading = false);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid email or password')),
      );
      return;
    }

    /// ✅ STEP 1: Check local profile flag FIRST
    final isProfileDone = await TokenService.isProfileCompleted();

    if (isProfileDone) {
      // ✅ Business already setup → go home
      Navigator.pushReplacementNamed(context, '/vendor/home');
      return;
    }

    /// ✅ STEP 2: Only FIRST TIME → fetch backend profile
    final vendor = await VendorProfileViewModel.fetchVendorDetails();

    final hasCompletedProfile =
        vendor != null &&
        vendor.gstNumber != null &&
        vendor.gstNumber!.isNotEmpty;

    if (hasCompletedProfile) {
      // ✅ Save once forever
      await TokenService.setProfileCompleted(true);

      Navigator.pushReplacementNamed(context, '/vendor/home');
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const VendorBusinessSetupScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E6),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF9F0A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.celebration,
                      color: Colors.white, size: 30),
                ),
                const SizedBox(height: 14),
                const Text(
                  'EventAllInOne',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Everything for your events, all in one place',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                _input(
                  controller: emailController,
                  icon: Icons.email,
                  hint: 'Email',
                ),
                const SizedBox(height: 14),
                _input(
                  controller: passwordController,
                  icon: Icons.lock,
                  hint: 'Password',
                  isPassword: true,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF9F0A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: isLoading ? null : _login,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Log In  →'),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? "),
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, '/signup'),
                      child: const Text(
                        'Create Account',
                        style: TextStyle(
                          color: Color(0xFFFF9F0A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF9F9F9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
