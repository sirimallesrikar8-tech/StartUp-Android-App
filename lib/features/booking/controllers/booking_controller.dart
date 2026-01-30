class VendorBookingModel {
  final int bookingId;
  final String customerName;
  final String eventType;
  final String eventDate;
  final String status;

  VendorBookingModel({
    required this.bookingId,
    required this.customerName,
    required this.eventType,
    required this.eventDate,
    required this.status,
  });

  factory VendorBookingModel.fromJson(Map<String, dynamic> json) {
    return VendorBookingModel(
      bookingId: json['bookingId'],
      customerName: json['userName'] ?? 'Customer',
      eventType: json['slotId'] != null ? 'Slot Booking' : 'Event',
      eventDate: json['slotDate'] ?? '',
      status: json['status'] ?? 'PENDING',
    );
  }
}
