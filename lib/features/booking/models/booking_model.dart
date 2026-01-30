class BookingModel {
  final int id;
  final String userName;
  final String eventDate;
  final String status;

  BookingModel({
    required this.id,
    required this.userName,
    required this.eventDate,
    required this.status,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'],
      userName: json['userName'] ?? 'User',
      eventDate: json['eventDate'] ?? '',
      status: json['status'] ?? 'PENDING',
    );
  }
}
