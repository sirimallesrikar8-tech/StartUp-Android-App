import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../models/viewmodels/vendor_dashboard_viewmodel.dart';
import '../../services/vendor_media_service.dart';
import 'package:eventallinone_app/core/services/token_service.dart';
import 'package:eventallinone_app/core/config/api_endpoints.dart';

class VendorDashboardScreen extends StatelessWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VendorDashboardViewModel()..loadDashboard(),
      child: Consumer<VendorDashboardViewModel>(
        builder: (context, vm, _) {
          if (vm.loading) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Colors.orange),
              ),
            );
          }

          return Scaffold(
            backgroundColor: const Color(0xFFFFFCF7),

            // -----------------------------
            // APP BAR
            // -----------------------------
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
              title: const Text(
                "Vendor Dashboard",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundImage: vm.profileImage != null
                      ? NetworkImage(vm.profileImage!)
                      : null,
                  child: vm.profileImage == null
                      ? const Icon(Icons.store)
                      : null,
                ),
              ),
            ),

            // -----------------------------
            // BODY
            // -----------------------------
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Good Morning, ${vm.businessName}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text("Here’s what’s happening today."),
                  const SizedBox(height: 20),

                  _businessCard(context, vm),

                  const SizedBox(height: 24),
                  const Text(
                    "Performance Overview",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      _statCard(
                        title: "Total Earnings",
                        value: "₹${vm.totalEarnings}",
                        icon: Icons.currency_rupee,
                      ),
                      const SizedBox(width: 12),
                      _statCard(
                        title: "Bookings",
                        value: "${vm.recentBookings}",
                        icon: Icons.calendar_today,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  _reviewsCard(context, vm.reviewCount, vm.rating),

                  const SizedBox(height: 24),
                  const Text(
                    "My Portfolio",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _portfolioSection(context, vm),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // -----------------------------
  // BUSINESS CARD
  // -----------------------------
  Widget _businessCard(BuildContext context, VendorDashboardViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundImage:
                vm.profileImage != null ? NetworkImage(vm.profileImage!) : null,
            child: vm.profileImage == null
                ? const Icon(Icons.store)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vm.businessName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text("${vm.category} • ${vm.city}"),
                TextButton.icon(
                  onPressed: () {
                    if (vm.vendor == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to load details')),
                      );
                      return;
                    }

                    showModalBottomSheet(
                      context: context,
                      shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      builder: (_) => Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Business Details",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Text("Business Name: ${vm.vendor!.businessName ?? '-'}"),
                            Text("Owner Name: ${vm.vendor!.name ?? '-'}"),
                            Text("Mobile: ${vm.vendor!.phone ?? '-'}"),
                            Text("Email: ${vm.vendor!.email ?? '-'}"),
                            Text("GST: ${vm.vendor!.gstNumber ?? '-'}"),
                            Text("PAN: ${vm.vendor!.panOrTan ?? '-'}"),
                            Text("Aadhaar: ${vm.vendor!.aadharNumber ?? '-'}"),
                          ],
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.info_outline, size: 16),
                  label: const Text('View Details'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // PORTFOLIO
  // -----------------------------
  Widget _portfolioSection(
      BuildContext context, VendorDashboardViewModel vm) {
    if (vm.portfolioImages.isEmpty) {
      return Container(
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: const Text(
          "No portfolio uploaded yet",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return SizedBox(
      height: 170,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: vm.portfolioImages.length,
        itemBuilder: (_, i) {
          final image = vm.portfolioImages[i];

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    image['url'],
                    width: 130,
                    height: 170,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: () async {
                      final success =
                          await VendorMediaService.deleteMedia(
                        mediaId: image['id'],
                      );
                      if (success) vm.loadDashboard();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  // -----------------------------
  // REVIEWS
  // -----------------------------
  Widget _reviewsCard(
      BuildContext context, int reviews, double rating) {
    return InkWell(
      onTap: () => _showReviews(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "$reviews Reviews",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Chip(
              label: Text("$rating ★"),
              backgroundColor: Colors.green.shade100,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showReviews(BuildContext context) async {
    final vendorId = await TokenService.getVendorId();
    final token = await TokenService.getToken();

    if (vendorId == null || token == null) return;

    final res = await http.get(
      Uri.parse("${ApiEndpoints.vendors}/$vendorId/reviews"),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode != 200) return;

    final List reviews = jsonDecode(res.body);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: reviews.isEmpty
            ? const Center(child: Text("No reviews yet"))
            : ListView.builder(
                itemCount: reviews.length,
                itemBuilder: (_, i) {
                  final r = reviews[i];
                  return ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(r['userName'] ?? 'User'),
                    subtitle: Text(r['comment'] ?? 'No comment'),
                    trailing: Text("${r['rating']} ★"),
                  );
                },
              ),
      ),
    );
  }

  // -----------------------------
  // STATS CARD
  // -----------------------------
  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.orange),
            const SizedBox(height: 8),
            Text(title),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}