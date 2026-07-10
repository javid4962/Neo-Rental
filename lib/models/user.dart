class User {
  final String fullName;
  final String email;
  final String password;
  final String phoneNumber;
  final String? profileImage;
  final String? drivingLicense;
  final DateTime createdAt;

  User({
    required this.fullName,
    required this.email,
    required this.password,
    required this.phoneNumber,
    this.profileImage,
    this.drivingLicense,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'password': password,
      'phoneNumber': phoneNumber,
      'profileImage': profileImage,
      'drivingLicense': drivingLicense,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      profileImage: map['profileImage'],
      drivingLicense: map['drivingLicense'],
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  User copyWith({
    String? fullName,
    String? email,
    String? password,
    String? phoneNumber,
    String? profileImage,
    String? drivingLicense,
    DateTime? createdAt,
  }) {
    return User(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      password: password ?? this.password,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImage: profileImage ?? this.profileImage,
      drivingLicense: drivingLicense ?? this.drivingLicense,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
