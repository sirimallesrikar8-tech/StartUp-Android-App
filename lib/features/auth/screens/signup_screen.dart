import 'package:flutter/material.dart';
import '../../auth/models/signup_request.dart';
import '../../vendor/services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // User fields
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  // Vendor required fields
  final businessNameController = TextEditingController();
  final locationController = TextEditingController();

  bool isLoading = false;

  Future<void> _signup() async {
    setState(() => isLoading = true);

    final request = SignupRequest(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      password: passwordController.text.trim(),
      businessName: businessNameController.text.trim(),
      category: "Function Hall",
      location: locationController.text.trim(),
      // role = VENDOR automatically
    );

final success = await AuthService.signup(request);

    setState(() => isLoading = false);
    if (!mounted) return;

    if (success) {
      Navigator.pop(context); // back to login
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signup failed')),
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
              children: [
                const Text(
                  'Create your vendor account',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                // 👤 User info
                _input(nameController, 'Full Name', Icons.person),
                _input(emailController, 'Email Address', Icons.email),
                _input(phoneController, 'Mobile Number', Icons.phone),
                _input(passwordController, 'Password', Icons.lock,
                    isPassword: true),

                const SizedBox(height: 10),

                // 🏢 Vendor info (REQUIRED)
                _input(
                    businessNameController, 'Business Name', Icons.store),
                _input(locationController, 'Location', Icons.location_on),

                const SizedBox(height: 20),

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
                    onPressed: isLoading ? null : _signup,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Sign Up  →'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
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
      ),
    );
  }
}
