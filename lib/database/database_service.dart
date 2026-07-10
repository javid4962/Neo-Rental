import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/car.dart';
import '../models/user.dart';
import '../models/booking.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();

  late Box _usersBox;
  late Box _carsBox;
  late Box _favoritesBox;
  late Box _bookingsBox;
  late Box _recentSearchesBox;
  late SharedPreferences _prefs;

  Future<void> init() async {
    await Hive.initFlutter();
    
    _usersBox = await Hive.openBox('users');
    _carsBox = await Hive.openBox('cars');
    _favoritesBox = await Hive.openBox('favorites');
    _bookingsBox = await Hive.openBox('bookings');
    _recentSearchesBox = await Hive.openBox('recentSearches');
    
    _prefs = await SharedPreferences.getInstance();

    await _seedCarsIfEmpty();
  }
  
  // SharedPreferences keys
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyActiveUserEmail = 'active_user_email';

  // Seed method
  Future<void> _seedCarsIfEmpty() async {
    if (_carsBox.isEmpty) {
      try {
        final jsonString = await rootBundle.loadString('assets/data/cars.json');
        final List<dynamic> jsonList = jsonDecode(jsonString);
        for (var carMap in jsonList) {
          if (carMap is Map<String, dynamic>) {
            await _carsBox.put(carMap['id'], carMap);
          }
        }
      } catch (e) {
        // Safe fallback in case of loading issues during tests or startup
        print('Error seeding cars database: $e');
      }
    }
  }

  // Auth Operations
  Future<void> saveUser(User user) async {
    await _usersBox.put(user.email, user.toMap());
  }

  User? getUser(String email) {
    final map = _usersBox.get(email);
    if (map == null) return null;
    return User.fromMap(Map<String, dynamic>.from(map));
  }

  // Cars Operations
  List<Car> getAllCars() {
    return _carsBox.values
        .map((map) => Car.fromMap(Map<String, dynamic>.from(map)))
        .toList();
  }

  Future<void> updateCarAvailability(String carId, bool isAvailable) async {
    final map = _carsBox.get(carId);
    if (map != null) {
      final carMap = Map<String, dynamic>.from(map);
      carMap['isAvailable'] = isAvailable;
      await _carsBox.put(carId, carMap);
    }
  }

  // Favorites Operations
  Future<void> toggleFavorite(String email, String carId) async {
    final key = '${email}_$carId';
    if (_favoritesBox.containsKey(key)) {
      await _favoritesBox.delete(key);
    } else {
      await _favoritesBox.put(key, carId);
    }
  }

  List<String> getUserFavorites(String email) {
    final list = <String>[];
    for (var key in _favoritesBox.keys) {
      if (key.toString().startsWith('${email}_')) {
        list.add(_favoritesBox.get(key) as String);
      }
    }
    return list;
  }

  bool isFavorite(String email, String carId) {
    return _favoritesBox.containsKey('${email}_$carId');
  }

  // Bookings Operations
  Future<void> saveBooking(Booking booking) async {
    await _bookingsBox.put(booking.id, booking.toMap());
  }

  List<Booking> getUserBookings(String email) {
    return _bookingsBox.values
        .map((map) => Booking.fromMap(Map<String, dynamic>.from(map)))
        .where((booking) => booking.userEmail == email)
        .toList();
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    final map = _bookingsBox.get(bookingId);
    if (map != null) {
      final bookingMap = Map<String, dynamic>.from(map);
      bookingMap['status'] = status;
      await _bookingsBox.put(bookingId, bookingMap);
    }
  }

  // Recent Searches
  Future<void> saveSearchQuery(String email, String query) async {
    if (query.trim().isEmpty) return;
    final key = email;
    List<String> searches = List<String>.from(_recentSearchesBox.get(key, defaultValue: []));
    searches.remove(query);
    searches.insert(0, query);
    if (searches.length > 5) {
      searches = searches.sublist(0, 5);
    }
    await _recentSearchesBox.put(key, searches);
  }

  List<String> getRecentSearches(String email) {
    return List<String>.from(_recentSearchesBox.get(email, defaultValue: []));
  }

  Future<void> clearRecentSearches(String email) async {
    await _recentSearchesBox.delete(email);
  }

  // SharedPreferences Options
  bool getOnboardingCompleted() {
    return _prefs.getBool(_keyOnboardingCompleted) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _prefs.setBool(_keyOnboardingCompleted, completed);
  }

  String getThemeMode() {
    return _prefs.getString(_keyThemeMode) ?? 'system';
  }

  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(_keyThemeMode, mode);
  }

  String? getActiveUserEmail() {
    return _prefs.getString(_keyActiveUserEmail);
  }

  Future<void> setActiveUserEmail(String? email) async {
    if (email == null) {
      await _prefs.remove(_keyActiveUserEmail);
    } else {
      await _prefs.setString(_keyActiveUserEmail, email);
    }
  }

  double getWalletBalance(String email) {
    return _prefs.getDouble('wallet_balance_$email') ?? 15000.0;
  }

  Future<void> setWalletBalance(String email, double balance) async {
    await _prefs.setDouble('wallet_balance_$email', balance);
  }
}
