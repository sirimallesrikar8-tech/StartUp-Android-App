import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile.dart';

class EventAllInOneScreen extends StatefulWidget {
  final String userEmail;
  final int userId;

  const EventAllInOneScreen({
    super.key,
    required this.userEmail,
    required this.userId,
  });

  @override
  State<EventAllInOneScreen> createState() => _EventAllInOneScreenState();
}

class _EventAllInOneScreenState extends State<EventAllInOneScreen>
    with SingleTickerProviderStateMixin {
  int _currentPage = 0;
  Timer? _timer;

  bool _sliderExpanded = false;
  bool _showAllDistricts = false;

  String _displayName = '';
  String _userLocation = '';

  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();

  late AnimationController _arrowController;
  late Animation<double> _arrowRotation;

  final List<String> sliderImages = [
    'assets/images/hall.png',
  ];

  final List<String> _districts = [
    "Hyderabad",
    "Rangareddy",
    "Medchal",
    "Warangal",
    "Karimnagar",
    "Nizamabad",
    "Khammam",
    "Yadadri",
    "Mahabubnagar",
    "Suryapet",
    "Sangareddy",
    "Adilabad",
    "Nalgonda",
    "Siddipet",
  ];

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _startSliderTimer();

    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _arrowRotation =
        Tween<double>(begin: 0, end: 0.5).animate(_arrowController);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _arrowController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    _displayName =
        prefs.getString('userName') ?? widget.userEmail.split('@').first;
    _userLocation = prefs.getString('userLocation') ?? '';
    if (!mounted) return;
    setState(() {});
  }

  void _startSliderTimer() {
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_pageController.hasClients && !_sliderExpanded) {
        _currentPage = (_currentPage + 1) % sliderImages.length;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  /// ================= SLIDER =================
  Widget _buildSlider() {
    final screenHeight = MediaQuery.of(context).size.height;

    return GestureDetector(
      onTap: () {
        setState(() {
          _sliderExpanded = !_sliderExpanded;
          _sliderExpanded
              ? _arrowController.forward()
              : _arrowController.reverse();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        height: _sliderExpanded ? screenHeight * 0.5 : 180,
        width: double.infinity,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: sliderImages.length,
                itemBuilder: (_, i) => Image.asset(
                  sliderImages[i],
                  fit: BoxFit.cover,
                  color: Colors.black.withOpacity(0.35),
                  colorBlendMode: BlendMode.darken,
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Welcome to",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text("EventAllInOne",
                        style: GoogleFonts.poppins(
                            color: const Color(0xFFFF9800),
                            fontSize: 26,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: RotationTransition(
                  turns: _arrowRotation,
                  child: const Icon(Icons.keyboard_arrow_down,
                      color: Colors.white, size: 30),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= DISTRICTS =================
  Widget _buildDistrictsSection() {
    final visible =
        _showAllDistricts ? _districts : _districts.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Districts We Serve",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            GestureDetector(
              onTap: () =>
                  setState(() => _showAllDistricts = !_showAllDistricts),
              child: Text(
                _showAllDistricts ? "Hide Districts" : "Show Districts",
                style: const TextStyle(
                    color: Color(0xFFFF8A00),
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, constraints) {
          const spacing = 12.0;
          final itemWidth = (constraints.maxWidth - spacing) / 2;

          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: visible
                .map((d) => SizedBox(
                      width: itemWidth,
                      child: _districtChip(d),
                    ))
                .toList(),
          );
        }),
      ],
    );
  }

  Widget _districtChip(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.location_city,
              size: 16, color: Color(0xFFFF8A00)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  /// ================= ABOUT US =================
  Widget _buildAboutUsCard() {
    return Container(
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFFFB74D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "ABOUT US",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Heading
          const Text(
            "We Make Planning Easy",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          // Description
          const Text(
            "Discover our mission to connect you with the best vendors for unforgettable moments.",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          // Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    "Learn More",
                    style: TextStyle(
                      color: Color(0xFFFF9800),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward, color: Color(0xFFFF9800)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildSlider(),
            const SizedBox(height: 24),
            _buildDistrictsSection(),
            _buildAboutUsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Hello, $_displayName",
            style: GoogleFonts.pacifico(fontSize: 26)),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProfilePage(
                userId: widget.userId,
                userEmail: widget.userEmail,
              ),
            ),
          ),
          child: CircleAvatar(
            radius: 24,
            backgroundColor: Colors.orange.shade200,
            child: const Icon(Icons.person, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
