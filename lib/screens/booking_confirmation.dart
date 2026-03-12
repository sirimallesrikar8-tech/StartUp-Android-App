import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

import 'booking_history.dart';
import 'main_nav.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final int vendorId;
  final String vendorName;
  final String vendorCategory;
  final String vendorImage;
  final String vendorLocation;
  final List<Map<String, dynamic>> selectedSlots;
  final int userId;

  const BookingConfirmationScreen({
    super.key,
    required this.vendorId,
    required this.vendorName,
    required this.vendorCategory,
    required this.vendorImage,
    this.vendorLocation = '',
    required this.selectedSlots,
    required this.userId,
  });

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  bool isLoading = true;
  List<String> bookingIds = [];
  final String baseUrl = 'https://startup-backend-odvu.onrender.com';

  @override
  void initState() {
    super.initState();
    _bookSlotsSafely();
  }

  // ================= SAFE PARSERS =================
  DateTime _asDateTime(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  String _formatDate(DateTime date) => DateFormat('dd MMM, yyyy').format(date);

  String _formatTime(String time) {
    try {
      final dt = DateFormat('HH:mm').parse(time);
      return DateFormat('hh:mm a').format(dt);
    } catch (_) {
      return time;
    }
  }

  // ================= BOOKING =================
  Future<void> _bookSlotsSafely() async {
    try {
      List<Map<String, dynamic>> bookedSlots = [];

      for (final slot in widget.selectedSlots) {
        final slotId = slot['slotId'] ?? slot['id'];
        final price = slot['price'] ?? 0;

        final start = _asDateTime(slot['startDateTime']);
        final end = _asDateTime(slot['endDateTime']);

        if (slotId == null) continue;

        final response = await http.post(
          Uri.parse('$baseUrl/api/bookings/book-slot'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "slotId": slotId,
            "userId": widget.userId,
            "vendorId": widget.vendorId,
            "date": start.toIso8601String(),
            "time":
                "${DateFormat('HH:mm').format(start)}-${DateFormat('HH:mm').format(end)}",
            "totalPrice": price is num ? price.toInt() : 0,
          }),
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = jsonDecode(response.body);
          if (data['bookingId'] != null) {
            bookedSlots.add({
              'bookingId': data['bookingId'],
              'vendorName': widget.vendorName,
              'vendorImage': widget.vendorImage,
              'slotDate': data['slotDate'] ?? start.toIso8601String(),
              'slotStartTime':
                  data['slotStartTime'] ?? DateFormat('HH:mm').format(start),
              'slotEndTime':
                  data['slotEndTime'] ?? DateFormat('HH:mm').format(end),
              'status': 'PENDING',
            });
          }
        }
      }

      bookingIds =
          bookedSlots.map((e) => e['bookingId'].toString()).toList();
      isLoading = false;

      if (bookedSlots.isNotEmpty && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BookingHistoryScreen(
              userId: widget.userId,
              newBookings: bookedSlots,
            ),
          ),
        );
      }

      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final totalPrice = widget.selectedSlots.fold<int>(
      0,
      (sum, s) =>
          sum + ((s['price'] is num) ? (s['price'] as num).toInt() : 0),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ------------------- CONFIRMATION TEXT -------------------
                Text(
                  "Booking Confirmed!",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.selectedSlots.isEmpty
                      ? "No slots selected"
                      : "Your request for ${widget.vendorName} has been successfully placed.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),

                const SizedBox(height: 24),

                // ------------------- VENDOR IMAGE -------------------
                if (widget.vendorImage.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.network(
                      widget.vendorImage,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child:
                        const Icon(Icons.store, size: 80, color: Colors.orange),
                  ),

                const SizedBox(height: 24),

                // ------------------- SLOT DETAILS -------------------
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...widget.selectedSlots.map((s) {
                        final start = _asDateTime(s['startDateTime']);
                        final end = _asDateTime(s['endDateTime']);
                        return Column(
                          children: [
                            _infoRow(Icons.calendar_today, "Date",
                                _formatDate(start)),
                            _infoRow(
                              Icons.schedule,
                              "Time",
                              "${_formatTime(DateFormat('HH:mm').format(start))} - "
                              "${_formatTime(DateFormat('HH:mm').format(end))}",
                            ),
                            const Divider(),
                          ],
                        );
                      }),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total",
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              "₹$totalPrice",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFFF9800),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ------------------- BUTTONS -------------------
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            mainShellTabNotifier.value = 2;
                            Navigator.popUntil(
                                context, (route) => route.isFirst);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF7800),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            "View Booking",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: () => Navigator.popUntil(
                              context, (r) => r.isFirst),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFFFF7800), width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            "Back to Home",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFF7800),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFFFF9800)),
          const SizedBox(width: 10),
          Text(
            "$label:",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
