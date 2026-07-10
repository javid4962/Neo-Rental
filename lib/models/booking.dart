class Booking {
  final String id;
  final String userEmail;
  final String carId;
  final String carBrand;
  final String carModel;
  final String carImage;
  final DateTime pickupDate;
  final DateTime returnDate;
  final String pickupLocation;
  final bool hasInsurance;
  final double insuranceCost;
  final int totalDays;
  final double totalPrice;
  final String status; // 'Upcoming', 'Completed', 'Cancelled'
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.userEmail,
    required this.carId,
    required this.carBrand,
    required this.carModel,
    required this.carImage,
    required this.pickupDate,
    required this.returnDate,
    required this.pickupLocation,
    required this.hasInsurance,
    required this.insuranceCost,
    required this.totalDays,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userEmail': userEmail,
      'carId': carId,
      'carBrand': carBrand,
      'carModel': carModel,
      'carImage': carImage,
      'pickupDate': pickupDate.toIso8601String(),
      'returnDate': returnDate.toIso8601String(),
      'pickupLocation': pickupLocation,
      'hasInsurance': hasInsurance,
      'insuranceCost': insuranceCost,
      'totalDays': totalDays,
      'totalPrice': totalPrice,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] ?? '',
      userEmail: map['userEmail'] ?? '',
      carId: map['carId'] ?? '',
      carBrand: map['carBrand'] ?? '',
      carModel: map['carModel'] ?? '',
      carImage: map['carImage'] ?? '',
      pickupDate: DateTime.parse(map['pickupDate'] ?? DateTime.now().toIso8601String()),
      returnDate: DateTime.parse(map['returnDate'] ?? DateTime.now().toIso8601String()),
      pickupLocation: map['pickupLocation'] ?? '',
      hasInsurance: map['hasInsurance'] ?? false,
      insuranceCost: (map['insuranceCost'] as num?)?.toDouble() ?? 0.0,
      totalDays: (map['totalDays'] as num?)?.toInt() ?? 1,
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] ?? 'Upcoming',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Booking copyWith({
    String? id,
    String? userEmail,
    String? carId,
    String? carBrand,
    String? carModel,
    String? carImage,
    DateTime? pickupDate,
    DateTime? returnDate,
    String? pickupLocation,
    bool? hasInsurance,
    double? insuranceCost,
    int? totalDays,
    double? totalPrice,
    String? status,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      userEmail: userEmail ?? this.userEmail,
      carId: carId ?? this.carId,
      carBrand: carBrand ?? this.carBrand,
      carModel: carModel ?? this.carModel,
      carImage: carImage ?? this.carImage,
      pickupDate: pickupDate ?? this.pickupDate,
      returnDate: returnDate ?? this.returnDate,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      hasInsurance: hasInsurance ?? this.hasInsurance,
      insuranceCost: insuranceCost ?? this.insuranceCost,
      totalDays: totalDays ?? this.totalDays,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
