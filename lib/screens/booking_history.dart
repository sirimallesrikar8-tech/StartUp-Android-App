import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/api_client.dart';
import 'review_screen.dart';

class BookingHistoryScreen extends StatefulWidget {
  final int userId;
  final String? token; // ✅ token added
  final List<Map<String, dynamic>>? newBookings;

  const BookingHistoryScreen({
    super.key,
    required this.userId,
    this.token,
    this.newBookings,
  });

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  bool showUpcoming = true;
  bool isLoading = true;
  List<Map<String, dynamic>> bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  /// ✅ Load bookings from API
  Future<void> _loadBookings() async {
    setState(() => isLoading = true);

    try {
      final data = await ApiClient.getJsonList(
        '/bookings/user/${widget.userId}',
        token: widget.token, // ✅ pass token to API
      );

      bookings = data
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      if (widget.newBookings != null && widget.newBookings!.isNotEmpty) {
        bookings.insertAll(0, widget.newBookings!);
      }

      _normalizeBookings(bookings);
      await _markReviewedBookings();

      // determine which tab to show
      showUpcoming = bookings.any((b) =>
          ['PENDING', 'ACCEPTED', 'CONFIRMED', 'UPCOMING']
              .contains(b['status']));
    } catch (e) {
      debugPrint('❌ Booking load error: $e');
    }

    if (mounted) setState(() => isLoading = false);
  }

  /// Normalize data fields for consistency
  void _normalizeBookings(List<Map<String, dynamic>> list) {
    for (var b in list) {
      b['status'] = (b['status'] ?? 'PENDING').toString().toUpperCase();
      b['vendorName'] = b['vendorName'] ?? b['vendor']?['name'] ?? 'Vendor';
      b['vendorImage'] =
          b['vendorImage'] ?? b['vendor']?['profileImage'] ?? '';
      b['bookingId'] = b['bookingId'] ?? b['id'] ?? 0;
      b['vendorId'] = b['vendorId'] ?? b['vendor_id'] ?? b['vendor']?['id'];
      b['slotDate'] = b['slotDate'] ?? '';
      b['slotStartTime'] = b['slotStartTime'] ?? '';
      b['slotEndTime'] = b['slotEndTime'] ?? '';
      b['isReviewed'] = false;

      if (b['slotDate'] != null && b['slotStartTime'] != null) {
        final dtStr = '${b['slotDate']} ${b['slotStartTime']}';
        b['slotStartDateTime'] = DateTime.tryParse(dtStr);
      }
    }
  }

  /// ✅ Check if completed bookings have been reviewed
  Future<void> _markReviewedBookings() async {
    final completedBookings =
        bookings.where((b) => b['status'] == 'COMPLETED' && b['vendorId'] != null);

    for (var b in completedBookings) {
      try {
        final reviews = await ApiClient.getJsonList(
          '/vendors/${b['vendorId']}/reviews',
          token: widget.token, // ✅ pass token
        );
        b['isReviewed'] = reviews.any((r) => r['userId'] == widget.userId);
      } catch (_) {
        // fail silently
      }
    }
  }

  List<Map<String, dynamic>> get upcomingBookings => bookings
      .where((b) =>
          ['PENDING', 'ACCEPTED', 'CONFIRMED', 'UPCOMING'].contains(b['status']))
      .toList();

  List<Map<String, dynamic>> get completedBookings => bookings
      .where((b) =>
          ['COMPLETED', 'REJECTED', 'CANCELLED'].contains(b['status']))
      .toList();

  String formatDate(String? d) {
    if (d == null || d.isEmpty) return '-';
    final dt = DateTime.tryParse(d);
    return dt == null ? '-' : DateFormat('MMM dd, yyyy').format(dt);
  }

  String formatTime(String? start, [String? end]) {
    if (start == null || start.isEmpty) return '-';
    try {
      final s = DateFormat('hh:mm a').format(DateFormat('HH:mm').parse(start));
      if (end != null && end.isNotEmpty) {
        final e = DateFormat('hh:mm a').format(DateFormat('HH:mm').parse(end));
        return '$s - $e';
      }
      return s;
    } catch (_) {
      return start;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = showUpcoming ? upcomingBookings : completedBookings;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            _tabs(),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : data.isEmpty
                      ? const Center(child: Text("No bookings found"))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: data.length,
                          itemBuilder: (_, i) => _bookingCard(data[i]),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: const BoxDecoration(
          color: Colors.orange,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        child: const Center(
          child: Text(
            'My Bookings',
            style: TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      );

  Widget _tabs() => Row(
        children: [
          _tab("Upcoming", showUpcoming, () => setState(() => showUpcoming = true)),
          _tab("Completed", !showUpcoming, () => setState(() => showUpcoming = false)),
        ],
      );

  Widget _tab(String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: active ? Colors.orange : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bookingCard(Map<String, dynamic> b) {
    final imageUrl =
        (b['vendorImage'] as String).isNotEmpty ? b['vendorImage'] : null;

    final isCompleted = b['status'] == 'COMPLETED';
    final isReviewed = b['isReviewed'] == true;

    Color statusBackgroundColor(String status) {
      switch (status) {
        case "PENDING":
          return const Color(0xFFFFE7D9);
        case "ACCEPTED":
        case "CONFIRMED":
        case "UPCOMING":
          return const Color(0xFFDFF7E0);
        case "COMPLETED":
        case "REJECTED":
        case "CANCELLED":
          return const Color(0xFFF2F2F2);
        default:
          return Colors.grey.shade300;
      }
    }

    Color statusTextColor(String status) {
      switch (status) {
        case "PENDING":
          return Colors.orange.shade700;
        case "ACCEPTED":
        case "CONFIRMED":
        case "UPCOMING":
          return Colors.green.shade700;
        case "COMPLETED":
        case "REJECTED":
        case "CANCELLED":
          return Colors.grey.shade600;
        default:
          return Colors.black87;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: imageUrl == null ? Colors.grey.shade400 : null,
                backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
                child: imageUrl == null
                    ? const Icon(Icons.store, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  b['vendorName'] ?? 'Vendor',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBackgroundColor(b['status']),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  b['status'] ?? '',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: statusTextColor(b['status'] ?? ''),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Colors.orange),
              const SizedBox(width: 6),
              Text(formatDate(b['slotDate']),
                  style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 16),
              const Icon(Icons.schedule, size: 16, color: Colors.orange),
              const SizedBox(width: 6),
              Text(formatTime(b['slotStartTime'], b['slotEndTime']),
                  style: const TextStyle(fontSize: 13)),
            ],
          ),

          if (isCompleted) ...[
            const SizedBox(height: 16),
            if (!isReviewed)
              GestureDetector(
                onTap: () async {
                  if (b['vendorId'] == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text("Cannot leave review: Invalid vendorId")),
                    );
                    return;
                  }

                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WriteReviewScreen(
                        vendorId: b['vendorId'],
                        userId: widget.userId,
                      ),
                    ),
                  );

                  if (result == true) {
                    setState(() => b['isReviewed'] = true);
                  }
                },
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF8A3D), Color(0xFFFF6A00)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Center(
                    child: Text(
                      "Leave Review",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              )
            else
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Center(
                  child: Text(
                    "Reviewed",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}