import 'package:flutter/material.dart';
import '../../../database/database_service.dart';
import '../../../models/car.dart';

class FavoritesController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  List<Car> _favorites = [];

  List<Car> get favorites => _favorites;

  void loadFavorites(String email) {
    final favIds = _db.getUserFavorites(email);
    final allCars = _db.getAllCars();
    _favorites = allCars.where((car) => favIds.contains(car.id)).toList();
    notifyListeners();
  }

  Future<void> toggleFavorite(String email, Car car) async {
    await _db.toggleFavorite(email, car.id);
    loadFavorites(email);
  }

  bool isFavorite(String email, String carId) {
    return _db.isFavorite(email, carId);
  }
}
