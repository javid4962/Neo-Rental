class Car {
  final String id;
  final String brand;
  final String model;
  final String category;
  final List<String> images;
  final double pricePerDay;
  final double rating;
  final int reviewsCount;
  final String transmission;
  final String fuel;
  final int seats;
  final String description;
  final List<String> features;
  final Map<String, String> specifications;
  final bool isAvailable;

  Car({
    required this.id,
    required this.brand,
    required this.model,
    required this.category,
    required this.images,
    required this.pricePerDay,
    required this.rating,
    required this.reviewsCount,
    required this.transmission,
    required this.fuel,
    required this.seats,
    required this.description,
    required this.features,
    required this.specifications,
    required this.isAvailable,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'category': category,
      'images': images,
      'pricePerDay': pricePerDay,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'transmission': transmission,
      'fuel': fuel,
      'seats': seats,
      'description': description,
      'features': features,
      'specifications': specifications,
      'isAvailable': isAvailable,
    };
  }

  factory Car.fromMap(Map<String, dynamic> map) {
    return Car(
      id: map['id'] ?? '',
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      category: map['category'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      pricePerDay: (map['pricePerDay'] as num?)?.toDouble() ?? 0.0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (map['reviewsCount'] as num?)?.toInt() ?? 0,
      transmission: map['transmission'] ?? '',
      fuel: map['fuel'] ?? '',
      seats: (map['seats'] as num?)?.toInt() ?? 5,
      description: map['description'] ?? '',
      features: List<String>.from(map['features'] ?? []),
      specifications: Map<String, String>.from(map['specifications'] ?? {}),
      isAvailable: map['isAvailable'] ?? true,
    );
  }

  Car copyWith({
    String? id,
    String? brand,
    String? model,
    String? category,
    List<String>? images,
    double? pricePerDay,
    double? rating,
    int? reviewsCount,
    String? transmission,
    String? fuel,
    int? seats,
    String? description,
    List<String>? features,
    Map<String, String>? specifications,
    bool? isAvailable,
  }) {
    return Car(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      category: category ?? this.category,
      images: images ?? this.images,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      transmission: transmission ?? this.transmission,
      fuel: fuel ?? this.fuel,
      seats: seats ?? this.seats,
      description: description ?? this.description,
      features: features ?? this.features,
      specifications: specifications ?? this.specifications,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
