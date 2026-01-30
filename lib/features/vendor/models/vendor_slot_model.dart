class VendorSlot {
  final int id;
  final String date;
  final String startTime;
  final String endTime;
  final String status;

  VendorSlot({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
  });

  factory VendorSlot.fromJson(Map<String, dynamic> json) {
    return VendorSlot(
      id: json['id'],
      date: json['date'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      status: json['status'],
    );
  }
}