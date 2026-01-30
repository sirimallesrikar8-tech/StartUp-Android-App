import 'package:flutter/material.dart';
import 'vendor_media_upload_screen.dart';

class VendorServicesSetupScreen extends StatefulWidget {
  const VendorServicesSetupScreen({super.key});

  @override
  State<VendorServicesSetupScreen> createState() =>
      _VendorServicesSetupScreenState();
}

class _VendorServicesSetupScreenState
    extends State<VendorServicesSetupScreen> {
  final Set<String> _selectedCategories = {};
  bool _certified = false;

  bool get _isValid =>
      _selectedCategories.isNotEmpty && _certified;

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFFFF5EC);
    const primary = Color(0xFFF47521);
    const surface = Colors.white;
    const textDark = Color(0xFF1F2937);
    const textSub = Color(0xFF6B7280);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Services Setup',
          style: TextStyle(color: primary, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [primary, Colors.amber],
              ),
            ),
            child: const Text(
              '2/3',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Define your services',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Select the categories that best describe your services and set your base pricing.',
              style: TextStyle(color: textSub),
            ),
            const SizedBox(height: 24),

            /// ICON
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primary.withOpacity(0.1),
                          blurRadius: 20,
                        )
                      ],
                    ),
                    child: const Icon(Icons.room_service,
                        size: 40, color: primary),
                  ),
                  const Positioned(
                    bottom: 2,
                    right: 2,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.green,
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// CATEGORY LABEL
            Row(
              children: const [
                Text(
                  'Vendor Category',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(width: 8),
                Chip(
                  label: Text('Multi-select'),
                  backgroundColor: Color(0xFFFFE6D5),
                  labelStyle: TextStyle(color: primary),
                )
              ],
            ),
            const SizedBox(height: 12),

            /// CATEGORIES
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _category('Decorator', Icons.deck, primary),
                _category('Caterer', Icons.restaurant, primary),
                _category('Photographer', Icons.camera_alt, primary),
                _category('DJ', Icons.music_note, primary),
                _category('Venue', Icons.apartment, primary),
                _category('Hotel', Icons.hotel, primary),
              ],
            ),

            const SizedBox(height: 20),

            /// CHECKBOX
            Row(
              children: [
                Checkbox(
                  value: _certified,
                  activeColor: primary,
                  onChanged: (v) => setState(() => _certified = v ?? false),
                ),
                const Expanded(
                  child: Text(
                    'I certify that these service details are accurate.',
                    style: TextStyle(color: textSub),
                  ),
                )
              ],
            ),

            const SizedBox(height: 24),

            /// CONTINUE
            ElevatedButton(
              onPressed: _isValid
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const VendorMediaUploadScreen(),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Continue →',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 12),

            /// SAVE EXIT
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: BorderSide(color: primary.withOpacity(0.3)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Save & Exit',
                style: TextStyle(color: primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _category(String label, IconData icon, Color primary) {
    final selected = _selectedCategories.contains(label);

    return GestureDetector(
      onTap: () => _toggleCategory(label),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.1),
              blurRadius: 10,
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? Colors.white : Colors.grey),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle,
                  size: 16, color: Colors.white),
          ],
        ),
      ),
    );
  }
}