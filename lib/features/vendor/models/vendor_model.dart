class VendorModel {
  final String? businessName;
  final String? name;
  final String? phone;
  final String? email;
  final String? category;
  final String? location;
  final String? gstNumber;
  final String? aadharNumber;
  final String? panOrTan;

  VendorModel({
    this.businessName,
    this.name,
    this.phone,
    this.email,
    this.category,
    this.location,
    this.gstNumber,
    this.aadharNumber,
    this.panOrTan,
  });

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    return VendorModel(
      businessName: json['businessName'],
      name: json['name'] ?? json['ownerName'],
      phone: json['phone'] ?? json['mobile'],
      email: json['email'],
      category: json['category'],
      location: json['location'],
      gstNumber: json['gstNumber'],
      aadharNumber: json['aadharNumber'],
      panOrTan: json['panOrTan'],
    );
  }
}