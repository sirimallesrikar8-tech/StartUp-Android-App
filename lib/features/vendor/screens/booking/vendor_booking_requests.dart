import 'package:flutter/material.dart';

import '../../../booking/services/booking_service.dart';
import '../../../../core/services/token_service.dart';
import '../../models/vendor_booking_model.dart';

class VendorBookingRequestsScreen extends StatefulWidget {
  const VendorBookingRequestsScreen({super.key});

  @override
  State<VendorBookingRequestsScreen> createState() =>
      _VendorBookingRequestsScreenState();
}

class _VendorBookingRequestsScreenState
    extends State<VendorBookingRequestsScreen> {
  bool _loading = true;
  String? _error;
  List<VendorBookingModel> _bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final vendorId = await TokenService.getVendorId();
      if (vendorId == null) throw Exception('Vendor ID missing');

      final data = await BookingService.getVendorBookings(vendorId);

      final parsed = data
          .map<VendorBookingModel>(
              (e) => VendorBookingModel.fromJson(e))
          .toList();

      setState(() {
        _bookings = parsed;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _updateStatus(int bookingId, String status) async {
    final success = await BookingService.updateBookingStatus(
      bookingId: bookingId,
      status: status,
    );

    if (success) {
      _loadBookings();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status update failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF7),
      appBar: AppBar(
        title: const Text('Booking Requests'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            )
          : _error != null
              ? _errorView()
              : _bookings.isEmpty
                  ? _emptyView()
                  : _bookingList(),
    );
  }

  Widget _bookingList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _bookings.length,
      itemBuilder: (_, i) {
        final booking = _bookings[i];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.customerName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text("Event: ${booking.eventType}"),
              Text("Date: ${booking.eventDate}"),
              Text("Status: ${booking.status}"),
              const SizedBox(height: 12),

              if (booking.status == 'PENDING')
  Row(
    children: [
      Expanded(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
          ),
          onPressed: () => _updateStatus(
            booking.bookingId,
            'ACCEPTED', // ✅ CORRECT
          ),
          child: const Text('Accept'),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          onPressed: () => _updateStatus(
            booking.bookingId,
            'REJECTED', // ✅ CORRECT
          ),
          child: const Text('Reject'),
        ),
      ),
    ],
  ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyView() {
    return const Center(
      child: Text(
        'No booking requests yet',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loadBookings,
            child: const Text('Retry'),
          )
        ],
      ),
    );
  }
}