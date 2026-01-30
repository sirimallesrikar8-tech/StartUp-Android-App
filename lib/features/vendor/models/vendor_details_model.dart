class VendorDetailsModel {
  final String businessName;
  final String ownerName;
  final String phone;
  final String email;
  final String gstNumber;
  final String? panOrTan;
  final String? aadharNumber;

  VendorDetailsModel({
    required this.businessName,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.gstNumber,
    this.panOrTan,
    this.aadharNumber,
  });

  factory VendorDetailsModel.fromJson(Map<String, dynamic> json) {
    return VendorDetailsModel(
      businessName: json['businessName'] ?? '',
      ownerName: json['ownerName'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      gstNumber: json['gstNumber'] ?? '',
      panOrTan: json['panOrTan'],
      aadharNumber: json['aadharNumber'],
    );
  }
}
