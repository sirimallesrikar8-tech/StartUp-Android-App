import 'dart:async';
import 'package:flutter/material.dart';
import '../services/vendor_service.dart';
import 'service_provider_details.dart';

class DiscoverScreen extends StatefulWidget {
  final String userLocation;
  final int currentUserId;

  const DiscoverScreen({
    super.key,
    required this.userLocation,
    required this.currentUserId,
  });

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  bool isLoading = false;
  bool isFirstLoad = true;
  List<Map<String, dynamic>> vendors = [];
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ================= LOAD VENDORS =================
  Future<void> _loadVendors() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final name = isFirstLoad
          ? null
          : (_nameController.text.trim().isNotEmpty
              ? _nameController.text.trim()
              : null);

      final location = isFirstLoad
          ? null
          : (_locationController.text.trim().isNotEmpty
              ? _locationController.text.trim()
              : null);

      final result =
          await VendorService.fetchVendors(name: name, location: location);

      if (!mounted) return;

      setState(() {
        vendors = List<Map<String, dynamic>>.from(result);
        isLoading = false;
        isFirstLoad = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      debugPrint('❌ Error loading vendors: $e');
    }
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _loadVendors);
  }

  void _openVendor(Map<String, dynamic> vendor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceProviderDetailsScreen(
          vendorData: vendor['rawData'] ?? vendor,
          currentUserId: widget.currentUserId,
        ),
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Discover Vendors"),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // LOCATION SEARCH
            TextField(
              controller: _locationController,
              onChanged: (_) => _onSearchChanged(),
              decoration: InputDecoration(
                hintText: "Search by location",
                prefixIcon:
                    const Icon(Icons.location_on, color: Colors.orange),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // NAME SEARCH
            TextField(
              controller: _nameController,
              onChanged: (_) => _onSearchChanged(),
              decoration: InputDecoration(
                hintText: "Search by vendor name",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // RESULTS
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : vendors.isEmpty
                      ? const Center(child: Text("No vendors found"))
                      : ListView.builder(
                          itemCount: vendors.length,
                          itemBuilder: (_, i) => VendorCard(
                            vendor: vendors[i],
                            onTap: _openVendor,
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================= VENDOR CARD =======================
class VendorCard extends StatelessWidget {
  final Map<String, dynamic> vendor;
  final Function(Map<String, dynamic>) onTap;

  const VendorCard({
    super.key,
    required this.vendor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = vendor['businessName'] ?? vendor['name'] ?? 'Vendor';
    final category = vendor['category'] ?? '';
    final location = vendor['location'] ?? '';
    final imageUrl = vendor['profileImage'];

    return GestureDetector(
      onTap: () => onTap(vendor),
      child: Card(
        margin: const EdgeInsets.only(bottom: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        elevation: 6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
              child: Container(
                height: 180,
                width: double.infinity,
                color: Colors.grey.shade300,
                child: imageUrl != null && imageUrl.toString().isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.store,
                          size: 60,
                          color: Colors.grey,
                        ),
                      )
                    : const Icon(
                        Icons.store,
                        size: 60,
                        color: Colors.grey,
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAME
                  Row(
                    children: [
                      const Icon(Icons.store,
                          size: 18, color: Colors.orange),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // CATEGORY
                  Row(
                    children: [
                      const Icon(Icons.category,
                          size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(category),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // LOCATION
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          location,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // BOOK NOW
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => onTap(vendor),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        "Book Now",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
