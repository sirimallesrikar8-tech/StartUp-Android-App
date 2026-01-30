import 'package:flutter/material.dart';
import '../../../../core/services/token_service.dart';
import '../../../auth/screens/login_screen.dart';
import '../profile/vendor_business_profile_screen.dart';

class VendorSettingsScreen extends StatelessWidget {
  const VendorSettingsScreen({super.key});

  // -----------------------------
  // LOGOUT
  // -----------------------------
  Future<void> _logout(BuildContext context) async {
    await TokenService.clearAll();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E6),
      appBar: AppBar(
        title: const Text("Settings"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -----------------------------
            // SETTINGS CARD
            // -----------------------------
            _card(
              children: [
                _row(
                  icon: Icons.person_outline,
                  title: "Profile",
                  subtitle: "View and update business details",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const VendorBusinessProfileScreen()),
                    );
                  },
                ),
                _divider(),
                _row(
                  icon: Icons.palette_outlined,
                  title: "Theme",
                  trailing: Switch(
                    value: true,
                    onChanged: (_) {},
                    activeColor: Colors.orange,
                  ),
                ),
                _divider(),
                _row(
                  icon: Icons.calendar_today,
                  title: "Availability Rules",
                  subtitle: "Manage booking time preferences",
                  onTap: () {},
                ),
                _divider(),
                _row(
                  icon: Icons.currency_rupee,
                  title: "Pricing Rules",
                  subtitle: "Set dynamic pricing conditions",
                  onTap: () {},
                ),
                _divider(),
                _row(
                  icon: Icons.lock_outline,
                  title: "Account Security",
                  subtitle: "Password & login protection",
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 24),

            // -----------------------------
            // DANGER ZONE
            // -----------------------------
            const Text(
              "DANGER ZONE",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),

            _card(
              children: [
                _row(
                  icon: Icons.logout,
                  title: "Log Out",
                  onTap: () => _logout(context),
                ),
                _divider(),
                _row(
                  icon: Icons.delete_forever,
                  title: "Delete Account",
                  titleColor: Colors.red,
                  iconColor: Colors.red,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------
  // UI HELPERS (DO NOT TOUCH UI)
  // -----------------------------
  Widget _card({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(children: children),
    );
  }

  Widget _row({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
    Color? titleColor,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.orange),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: titleColor,
        ),
      ),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _divider() {
    return const Divider(height: 1);
  }
}