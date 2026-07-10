import 'package:flutter/material.dart';
import '../../../database/database_service.dart';
import '../../../models/car.dart';

class CarController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  
  List<Car> _allCars = [];
  List<Car> _filteredCars = [];
  List<Car> _recentlyViewed = [];
  
  String _selectedCategory = 'All';
  String _searchQuery = '';
  
  // Advanced search filters
  double _minPrice = 5000.0;
  double _maxPrice = 50000.0;
  RangeValues _priceRange = const RangeValues(5000.0, 50000.0);
  String? _selectedTransmission;
  String? _selectedFuel;
  int? _selectedSeats;
  double _minRating = 0.0;
  String _sortBy = 'Popular'; // 'Popular', 'Price: Low to High', 'Price: High to Low', 'Rating'

  CarController() {
    loadCars();
  }

  // Getters
  List<Car> get allCars => _allCars;
  List<Car> get filteredCars => _filteredCars;
  List<Car> get recentlyViewed => _recentlyViewed;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  RangeValues get priceRange => _priceRange;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  String? get selectedTransmission => _selectedTransmission;
  String? get selectedFuel => _selectedFuel;
  int? get selectedSeats => _selectedSeats;
  double get minRating => _minRating;
  String get sortBy => _sortBy;

  // Categories list
  List<String> get categories => ['All', 'Electric', 'Sports', 'SUV', 'Luxury'];

  void loadCars() {
    _allCars = _db.getAllCars();
    _applyFiltersAndSort();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFiltersAndSort();
  }

  void setSearchQuery(String query, {String? userEmail}) {
    _searchQuery = query;
    _applyFiltersAndSort();
    if (query.trim().isNotEmpty && userEmail != null) {
      _db.saveSearchQuery(userEmail, query.trim());
    }
  }

  void updateFilters({
    RangeValues? priceRange,
    String? transmission,
    String? fuel,
    int? seats,
    double? minRating,
    String? sortBy,
  }) {
    if (priceRange != null) _priceRange = priceRange;
    _selectedTransmission = transmission;
    _selectedFuel = fuel;
    _selectedSeats = seats;
    if (minRating != null) _minRating = minRating;
    if (sortBy != null) _sortBy = sortBy;
    
    _applyFiltersAndSort();
  }

  void clearFilters() {
    _priceRange = const RangeValues(5000.0, 50000.0);
    _selectedTransmission = null;
    _selectedFuel = null;
    _selectedSeats = null;
    _minRating = 0.0;
    _sortBy = 'Popular';
    _selectedCategory = 'All';
    _searchQuery = '';
    
    _applyFiltersAndSort();
  }

  void addToRecentlyViewed(Car car) {
    _recentlyViewed.removeWhere((c) => c.id == car.id);
    _recentlyViewed.insert(0, car);
    if (_recentlyViewed.length > 5) {
      _recentlyViewed = _recentlyViewed.sublist(0, 5);
    }
    notifyListeners();
  }

  void _applyFiltersAndSort() {
    List<Car> results = List.from(_allCars);

    // 1. Category Filter
    if (_selectedCategory != 'All') {
      results = results.where((car) => car.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();
    }

    // 2. Search Query Filter
    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      results = results.where((car) {
        return car.brand.toLowerCase().contains(query) ||
            car.model.toLowerCase().contains(query) ||
            car.category.toLowerCase().contains(query);
      }).toList();
    }

    // 3. Price Filter
    results = results.where((car) {
      return car.pricePerDay >= _priceRange.start && car.pricePerDay <= _priceRange.end;
    }).toList();

    // 4. Transmission Filter
    if (_selectedTransmission != null) {
      results = results.where((car) => car.transmission.toLowerCase() == _selectedTransmission!.toLowerCase()).toList();
    }

    // 5. Fuel Filter
    if (_selectedFuel != null) {
      results = results.where((car) => car.fuel.toLowerCase() == _selectedFuel!.toLowerCase()).toList();
    }

    // 6. Seats Filter
    if (_selectedSeats != null) {
      results = results.where((car) => car.seats == _selectedSeats).toList();
    }

    // 7. Rating Filter
    if (_minRating > 0.0) {
      results = results.where((car) => car.rating >= _minRating).toList();
    }

    // 8. Sorting
    if (_sortBy == 'Popular') {
      results.sort((a, b) => b.reviewsCount.compareTo(a.reviewsCount));
    } else if (_sortBy == 'Price: Low to High') {
      results.sort((a, b) => a.pricePerDay.compareTo(b.pricePerDay));
    } else if (_sortBy == 'Price: High to Low') {
      results.sort((a, b) => b.pricePerDay.compareTo(a.pricePerDay));
    } else if (_sortBy == 'Rating') {
      results.sort((a, b) => b.rating.compareTo(a.rating));
    }

    _filteredCars = results;
    notifyListeners();
  }
}
