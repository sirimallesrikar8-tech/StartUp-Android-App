class VendorDetailsRequest {
  final String businessName;
  final String ownerName;
  final String phone;
  final String email;
  final String gstin;
  final String? aadhaar;
  final String? pan;

  VendorDetailsRequest({
    required this.businessName,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.gstin,
    this.aadhaar,
    this.pan,
  });

  Map<String, dynamic> toJson() {
    return {
      "businessName": businessName,
      "ownerName": ownerName,
      "phone": phone,
      "email": email,
      "gstin": gstin,
      if (aadhaar != null) "aadhaar": aadhaar,
      if (pan != null) "pan": pan,
    };
  }
}
