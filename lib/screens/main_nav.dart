import 'package:flutter/material.dart';
import 'event_all_in_one.dart';
import 'discover_vendors.dart';
import 'booking_history.dart';
import 'profile.dart';
import '../utils/token_storage.dart';
import 'welcome_screen.dart';

/// ✅ Global notifier to control tabs externally
ValueNotifier<int> mainShellTabNotifier = ValueNotifier<int>(0);

class MainShell extends StatefulWidget {
  final int userId;
  final String userEmail;
  final String userLocation;
  final int initialIndex;

  const MainShell({
    super.key,
    required this.userId,
    required this.userEmail,
    required this.userLocation,
    this.initialIndex = 0,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;
  late final List<Widget> _baseScreens;

  /// Booking screen loaded lazily
  Widget _bookingScreen = const SizedBox.shrink();
  bool _bookingLoaded = false;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex;

    _baseScreens = [
      EventAllInOneScreen(
        userEmail: widget.userEmail,
        userId: widget.userId,
      ),
      DiscoverScreen(
        userLocation: widget.userLocation,
        currentUserId: widget.userId,
      ),
    ];

    if (_currentIndex == 2) {
      _loadBookingScreenIfNeeded();
    }

    mainShellTabNotifier.addListener(_onExternalTabChange);
  }

  void _onExternalTabChange() {
    if (!mounted) return;

    setState(() {
      _currentIndex = mainShellTabNotifier.value;
      if (_currentIndex == 2) {
        _loadBookingScreenIfNeeded();
      }
    });
  }

  @override
  void dispose() {
    mainShellTabNotifier.removeListener(_onExternalTabChange);
    super.dispose();
  }

  /// ✅ Lazy-load booking screen
  Future<void> _loadBookingScreenIfNeeded() async {
    if (_bookingLoaded) return;

    final token = await TokenStorage.getToken();

    if (!mounted) return;

    setState(() {
      _bookingLoaded = true;
      _bookingScreen = BookingHistoryScreen(
        userId: widget.userId,
        token: token, // ✅ Pass token to BookingHistoryScreen
      );
    });
  }

  /// ✅ Open profile page
  Future<void> _openProfile() async {
    final result = await Navigator.push<String?>(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilePage(
          userId: widget.userId,
          userEmail: widget.userEmail,
        ),
      ),
    );

    /// 🔴 Handle logout
    if (result == 'logout' && mounted) {
      await TokenStorage.clearAll();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _baseScreens[0],
          _baseScreens[1],
          _bookingScreen,
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        onTap: (index) async {
          if (index == 2) {
            await _loadBookingScreenIfNeeded();
          } else if (index == 3) {
            await _openProfile();
            return; // Don't change index, profile opens separately
          }

          if (!mounted) return;
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "HOME",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: "VENDORS",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "BOOKINGS",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "PROFILE",
          ),
        ],
      ),
    );
  }
}