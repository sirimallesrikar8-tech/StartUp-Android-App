import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../services/vendor_service.dart';
import 'booking_confirmation.dart';
import 'package:share_plus/share_plus.dart';

class ServiceProviderDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> vendorData;
  final int currentUserId;

  const ServiceProviderDetailsScreen({
    super.key,
    required this.vendorData,
    required this.currentUserId,
  });

  @override
  State<ServiceProviderDetailsScreen> createState() =>
      _ServiceProviderDetailsScreenState();
}

class _ServiceProviderDetailsScreenState
    extends State<ServiceProviderDetailsScreen> {
  late final Map<String, dynamic> _vendor;

  bool _loadingSlots = false;
  bool _loadingReviews = false;

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<Map<String, dynamic>> _slots = [];
  List<Map<String, dynamic>> _selectedSlots = [];

  List<Map<String, dynamic>> _reviews = [];
  double _averageRating = 0.0;

  final Map<DateTime, bool> _datesWithAvailableSlots = {};
  final Map<DateTime, bool> _datesFullyBooked = {};

  static const Color kOrange = Color(0xFFFF7A2F);
  static const Color kGreen = Colors.green;
  static const Color kGray = Colors.grey;

  @override
  void initState() {
    super.initState();
    _vendor = widget.vendorData;
    _selectedDay = DateTime.now();

    _loadReviews();
    _preloadAvailableDates().then((_) {
      if (_selectedDay != null) _loadVendorSlots(_selectedDay!);
    });
  }

  // ================= LOAD REVIEWS =================
  Future<void> _loadReviews() async {
    final vendorId = _vendor['id'];
    if (vendorId == null) return;

    setState(() => _loadingReviews = true);

    try {
      final reviews = await VendorService.getVendorReviews(vendorId);
      if (!mounted) return;

      _reviews = List<Map<String, dynamic>>.from(reviews);

      if (_reviews.isNotEmpty) {
        final total = _reviews.fold<double>(
          0,
          (sum, r) => sum + ((r['rating'] ?? 0) as num).toDouble(),
        );
        _averageRating = total / _reviews.length;
      }
    } catch (e) {
      // optional: log error
    } finally {
      if (mounted) setState(() => _loadingReviews = false);
    }
  }

  // ================= LOAD SLOTS =================
  Future<void> _loadVendorSlots(DateTime date) async {
    final vendorId = _vendor['id'];
    if (vendorId == null) return;

    setState(() {
      _loadingSlots = true;
      _selectedSlots.clear();
    });

    try {
      final slotsResponse =
          await VendorService.getAvailableSlots(vendorId, date);
      final bookingsResponse = await VendorService.getBookedSlots(vendorId);

      final mergedSlots = <Map<String, dynamic>>[];

      // Merge available slots
      for (var slot in slotsResponse) {
        final start = slot['startDateTime'] is DateTime
            ? slot['startDateTime'] as DateTime
            : DateTime.tryParse(slot['startDateTime'].toString());
        final end = slot['endDateTime'] is DateTime
            ? slot['endDateTime'] as DateTime
            : DateTime.tryParse(slot['endDateTime'].toString());
        if (start == null || end == null) continue;

        mergedSlots.add({
          'id': slot['id'],
          'startDateTime': start,
          'endDateTime': end,
          'status': 'AVAILABLE',
        });
      }

      // Merge booked slots
      for (var b in bookingsResponse) {
        final slotDate = DateTime.tryParse(b['slotDate'].toString());
        if (slotDate == null || !isSameDay(slotDate, date)) continue;

        final start = DateTime.tryParse('${b['slotDate']}T${b['slotStartTime']}');
        final end = DateTime.tryParse('${b['slotDate']}T${b['slotEndTime']}');
        if (start == null || end == null) continue;

        final exists = mergedSlots.any((s) =>
            (s['startDateTime'] as DateTime).isAtSameMomentAs(start) &&
            (s['endDateTime'] as DateTime).isAtSameMomentAs(end));

        if (!exists &&
            (b['status'] == 'COMPLETED' ||
                b['status'] == 'ACCEPTED' ||
                b['status'] == 'PENDING')) {
          mergedSlots.add({
            'id': b['slotId'],
            'startDateTime': start,
            'endDateTime': end,
            'status': 'BOOKED',
          });
        }
      }

      if (!mounted) return;
      setState(() => _slots = mergedSlots);
    } catch (e) {
      // optional: log error
    } finally {
      if (mounted) setState(() => _loadingSlots = false);
    }
  }

  // ================= PRELOAD AVAILABLE DATES =================
  Future<void> _preloadAvailableDates() async {
    final vendorId = _vendor['id'];
    if (vendorId == null) return;

    final now = DateTime.now();

    for (int i = 0; i < 30; i++) {
      final date = now.add(Duration(days: i));

      final slots = await VendorService.getAvailableSlots(vendorId, date);
      final bookings = await VendorService.getBookedSlots(vendorId);

      final allSlots = <Map<String, dynamic>>[];

      for (var s in slots) {
        final start = s['startDateTime'] is DateTime
            ? s['startDateTime'] as DateTime
            : DateTime.tryParse(s['startDateTime'].toString());
        final end = s['endDateTime'] is DateTime
            ? s['endDateTime'] as DateTime
            : DateTime.tryParse(s['endDateTime'].toString());
        if (start == null || end == null) continue;

        allSlots.add({
          'id': s['id'],
          'startDateTime': start,
          'endDateTime': end,
          'status': 'AVAILABLE',
        });
      }

      for (var b in bookings) {
        final slotDate = DateTime.tryParse(b['slotDate'].toString());
        if (slotDate == null || !isSameDay(slotDate, date)) continue;

        if (b['status'] == 'COMPLETED' ||
            b['status'] == 'ACCEPTED' ||
            b['status'] == 'PENDING') {
          final start = DateTime.tryParse('${b['slotDate']}T${b['slotStartTime']}');
          final end = DateTime.tryParse('${b['slotDate']}T${b['slotEndTime']}');
          if (start == null || end == null) continue;

          allSlots.add({
            'id': b['slotId'],
            'startDateTime': start,
            'endDateTime': end,
            'status': 'BOOKED',
          });
        }
      }

      final hasAvailable = allSlots.any((s) => s['status'] == 'AVAILABLE');
      final allBooked =
          allSlots.isNotEmpty && allSlots.every((s) => s['status'] != 'AVAILABLE');

      final key = DateTime(date.year, date.month, date.day);

      if (hasAvailable) {
        _datesWithAvailableSlots[key] = true;
      } else if (allBooked) {
        _datesFullyBooked[key] = true;
      }
    }

    if (mounted) setState(() {});
  }

  // ================= FORMAT TIME =================
  String _formatTime(dynamic dateTime) {
    if (dateTime == null) return '';
    DateTime dt;
    if (dateTime is String) {
      dt = DateTime.tryParse(dateTime) ?? DateTime.now();
    } else if (dateTime is DateTime) {
      dt = dateTime;
    } else {
      return '';
    }
    return DateFormat('hh:mm a').format(dt);
  }

  // ================= CONFIRM BOOKING =================
  Future<void> _confirmBooking() async {
    if (_selectedSlots.isEmpty) return;

    try {
      final List<Map<String, dynamic>> bookedSlots = [];

      for (final slot in _selectedSlots) {
        final res = await VendorService.bookSlot(
          userId: widget.currentUserId,
          slotId: slot['id'],
        );
        bookedSlots.add({
          ...slot,
          'bookingId': res['bookingId'],
          'status': 'PENDING',
        });
      }

      if (!mounted) return;

      // Copy selected slots for passing to confirmation screen
      final booked = List<Map<String, dynamic>>.from(_selectedSlots);
      _selectedSlots.clear();

      // ===== NAVIGATE TO CONFIRMATION SCREEN FIRST =====
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingConfirmationScreen(
            vendorId: _vendor['id'],
            vendorName: _vendor['businessName'] ?? '',
            vendorCategory: _vendor['category'] ?? '',
            vendorImage: _vendor['profileImage'] ?? '',
            selectedSlots: booked,
            userId: widget.currentUserId,
          ),
        ),
      );

      // ===== THEN REFRESH SLOTS & DATES =====
      if (_selectedDay != null) await _loadVendorSlots(_selectedDay!);
      await _preloadAvailableDates();
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Booking failed: $e')),
      );
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3EC),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _vendorImageHeader(),
                Positioned(
                  top: 200,
                  left: 16,
                  right: 16,
                  child: _vendorCard(),
                ),
              ],
            ),
            const SizedBox(height: 80),
            _calendar(),
            _slotsView(),
            if (_selectedSlots.isNotEmpty && _selectedDay != null)
              _bookingSummary(),
            _confirmButton(),
          ],
        ),
      ),
    );
  }

  // ================= IMAGE HEADER =================
  Widget _vendorImageHeader() {
    final image = _vendor['profileImage'] as String?;

    return ClipPath(
      clipper: UShapeClipper(),
      child: Stack(
        children: [
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              image: image != null && image.isNotEmpty
                  ? DecorationImage(image: NetworkImage(image), fit: BoxFit.cover)
                  : null,
              color: Colors.grey.shade300,
            ),
            child: image == null || image.isEmpty
                ? const Icon(Icons.store, size: 80, color: Color(0xFFFFFFFF))
                : null,
          ),
          Positioned(
            top: 40,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.share),
                onPressed: () {
                  final name = _vendor['businessName'] ?? 'Vendor';
                  final link = _vendor['profileLink'] ?? '';
                  Share.share('Check out $name: $link');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= VENDOR CARD =================
  Widget _vendorCard() {
    final String businessName = _vendor['businessName'] ?? '';
    final String category = _vendor['category'] ?? '';
    final String location = _vendor['location'] ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            businessName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(category, style: const TextStyle(color: Colors.grey)),
          if (location.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(location, style: const TextStyle(color: Colors.grey)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.orange, size: 16),
              const SizedBox(width: 4),
              Text(_averageRating.toStringAsFixed(1)),
              const SizedBox(width: 6),
              Text(
                '(${_reviews.length} reviews)',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= CALENDAR =================
  Widget _calendar() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.now(),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
            onDaySelected: (d, f) {
              setState(() {
                _selectedDay = d;
                _focusedDay = f;
              });
              _loadVendorSlots(d);
            },
            headerStyle: const HeaderStyle(
              titleCentered: true,
              formatButtonVisible: false,
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (_, day, __) {
                final key = DateTime(day.year, day.month, day.day);
                if (_datesFullyBooked[key] == true) {
                  return const Positioned(
                      bottom: 6,
                      child: Icon(Icons.lock, size: 16, color: Colors.grey));
                }
                if (_datesWithAvailableSlots[key] == true) {
                  return const Positioned(
                      bottom: 6,
                      child: CircleAvatar(radius: 3, backgroundColor: kGreen));
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: const [
                  CircleAvatar(radius: 5, backgroundColor: kGreen),
                  SizedBox(width: 6),
                  Text('Available', style: TextStyle(fontSize: 12))
                ],
              ),
              const SizedBox(width: 16),
              Row(
                children: const [
                  Icon(Icons.lock, size: 12, color: Colors.grey),
                  SizedBox(width: 6),
                  Text('Booked', style: TextStyle(fontSize: 12))
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= SLOTS VIEW =================
  Widget _slotsView() {
    if (_loadingSlots) {
      return const Padding(
          padding: EdgeInsets.all(16), child: CircularProgressIndicator());
    }
    if (_slots.isEmpty) {
      return const Padding(
          padding: EdgeInsets.all(16), child: Text('No slots available'));
    }
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _slots.length,
        itemBuilder: (context, index) {
          final slot = _slots[index];
          final isSelected =
              _selectedSlots.any((s) => s['id'] == slot['id']);
          final isBooked = slot['status'] != 'AVAILABLE';

          return GestureDetector(
            onTap: isBooked
                ? null
                : () {
                    setState(() {
                      isSelected
                          ? _selectedSlots
                              .removeWhere((s) => s['id'] == slot['id'])
                          : _selectedSlots.add(slot);
                    });
                  },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: isSelected ? const Color.fromARGB(255, 249, 188, 96) : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                    color: isBooked ? Colors.grey.shade400 : Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_formatTime(slot['startDateTime'])} - ${_formatTime(slot['endDateTime'])}',
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : isBooked
                              ? Colors.grey
                              : Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (isBooked)
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(Icons.lock, size: 16, color: Colors.grey),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= BOOKING SUMMARY =================
  Widget _bookingSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Booking Summary',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.calendar_today,
                    size: 20, color: Color(0xFFFF9800)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _selectedSlots.map((slot) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '${DateFormat('MMM d, yyyy').format(_selectedDay!)} • '
                          '${_formatTime(slot['startDateTime'])} - ${_formatTime(slot['endDateTime'])}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= CONFIRM BUTTON =================
  Widget _confirmButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: _selectedSlots.isEmpty ? null : _confirmBooking,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF9800),
          minimumSize: const Size(double.infinity, 50),
        ),
        child: const Text('Confirm Booking'),
      ),
    );
  }
}

// ================= U-SHAPE CLIPPER =================
class UShapeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(
        size.width / 2, size.height + 50, size.width, size.height - 50);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
