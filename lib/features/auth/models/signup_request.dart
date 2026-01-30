class SignupRequest {
  final String name;
  final String email;
  final String phone;
  final String password;
  final String role;
  final String businessName;
  final String category;
  final String location;

  SignupRequest({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    this.role = "VENDOR", // ✅ FIXED
    required this.businessName,
    required this.category,
    required this.location,
  });

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "email": email,
      "phone": phone,
      "password": password,
      "role": role,
      "businessName": businessName,
      "category": category,
      "location": location,
    };
  }
}
