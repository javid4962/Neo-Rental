import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../database/database_service.dart';
import '../../../models/booking.dart';
import '../../../models/car.dart';

class BookingController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  
  DateTime? _pickupDate;
  DateTime? _returnDate;
  String _pickupLocation = 'Mumbai Airport (BOM)';
  bool _hasInsurance = false;
  double _insuranceRatePerDay = 1200.00;
  
  String? _appliedCoupon;
  double _discountAmount = 0.0;
  
  List<Booking> _userBookings = [];
  bool _isSaving = false;
  
  double _walletBalance = 15000.0;
  List<String> _notifications = [];
  String _currentUserEmail = '';

  // Getters
  DateTime? get pickupDate => _pickupDate;
  DateTime? get returnDate => _returnDate;
  String get pickupLocation => _pickupLocation;
  bool get hasInsurance => _hasInsurance;
  double get insuranceRatePerDay => _insuranceRatePerDay;
  String? get appliedCoupon => _appliedCoupon;
  double get discountAmount => _discountAmount;
  List<Booking> get userBookings => _userBookings;
  bool get isSaving => _isSaving;
  double get walletBalance => _walletBalance;
  List<String> get notifications => _notifications;
  int get activeNotificationCount => _notifications.length;

  int get loyaltyPoints {
    double totalSpent = 0;
    for (var b in _userBookings) {
      if (b.status == 'Completed' || b.status == 'Upcoming') {
        totalSpent += b.totalPrice;
      }
    }
    return (totalSpent * 0.1).toInt();
  }

  String get userTier {
    final count = _userBookings.where((b) => b.status != 'Cancelled').length;
    if (count == 0) return 'Silver Member';
    if (count < 3) return 'Gold Member';
    return 'VIP Platinum';
  }

  List<String> get pickupLocations => [
    'Mumbai Airport (BOM)',
    'Delhi Airport (DEL)',
    'Bengaluru Airport (BLR)',
    'Goa Airport (GOI)',
    'Downtown Luxury Hub (Mumbai)'
  ];

  void setDates(DateTime pickup, DateTime returnD) {
    _pickupDate = pickup;
    // Ensure return date is not before pickup
    if (returnD.isBefore(pickup)) {
      _returnDate = pickup.add(const Duration(days: 1));
    } else {
      _returnDate = returnD;
    }
    notifyListeners();
  }

  void setLocation(String location) {
    _pickupLocation = location;
    notifyListeners();
  }

  void toggleInsurance(bool value) {
    _hasInsurance = value;
    notifyListeners();
  }

  bool applyCoupon(String code, double basePrice) {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode == 'LUX20' || cleanCode == 'DRIVE20') {
      _appliedCoupon = cleanCode;
      _discountAmount = basePrice * 0.20; // 20% discount
      notifyListeners();
      return true;
    } else if (cleanCode == 'WELCOME10') {
      _appliedCoupon = cleanCode;
      _discountAmount = 1000.0; // Flat ₹1000
      notifyListeners();
      return true;
    }
    return false;
  }

  void removeCoupon() {
    _appliedCoupon = null;
    _discountAmount = 0.0;
    notifyListeners();
  }

  int get rentalDuration {
    if (_pickupDate == null || _returnDate == null) return 1;
    final diff = _returnDate!.difference(_pickupDate!).inDays;
    return diff <= 0 ? 1 : diff;
  }

  double calculateBaseCost(double pricePerDay) {
    return rentalDuration * pricePerDay;
  }

  double calculateInsuranceCost() {
    return _hasInsurance ? rentalDuration * _insuranceRatePerDay : 0.0;
  }

  double calculateTotal(double pricePerDay) {
    final base = calculateBaseCost(pricePerDay);
    final ins = calculateInsuranceCost();
    final total = base + ins - _discountAmount;
    return total < 0 ? 0.0 : total;
  }

  Future<Booking?> confirmBooking(Car car, String userEmail, {bool payWithWallet = false}) async {
    if (_pickupDate == null || _returnDate == null) return null;
    
    _isSaving = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 1000)); // Simulate write speed
      
      final bookingId = 'BK-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
      final base = calculateBaseCost(car.pricePerDay);
      final total = calculateTotal(car.pricePerDay);

      if (payWithWallet) {
        if (_walletBalance < total) {
          throw Exception('Insufficient Neo Wallet balance.');
        }
        _walletBalance -= total;
        await _db.setWalletBalance(userEmail, _walletBalance);
      }

      final newBooking = Booking(
        id: bookingId,
        userEmail: userEmail,
        carId: car.id,
        carBrand: car.brand,
        carModel: car.model,
        carImage: car.images.first,
        pickupDate: _pickupDate!,
        returnDate: _returnDate!,
        pickupLocation: _pickupLocation,
        hasInsurance: _hasInsurance,
        insuranceCost: calculateInsuranceCost(),
        totalDays: rentalDuration,
        totalPrice: total,
        status: 'Upcoming',
        createdAt: DateTime.now(),
      );

      await _db.saveBooking(newBooking);
      
      // Add notification for the user
      _notifications.insert(0, "Trip Confirmed: Your ${car.brand} ${car.model} is reserved for Mumbai Airport delivery.");
      
      _isSaving = false;
      resetBooking();
      loadUserBookings(userEmail); // Refresh bookings and points
      return newBooking;
    } catch (e) {
      _isSaving = false;
      notifyListeners();
      return null;
    }
  }

  void loadUserBookings(String email) {
    _currentUserEmail = email;
    _userBookings = _db.getUserBookings(email);
    // Sort bookings by creation date descending
    _userBookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    // Load wallet
    _walletBalance = _db.getWalletBalance(email);

    // Load mock notifications
    if (_notifications.isEmpty) {
      _notifications = [
        "Verify Driving License: Verify your mock license now to become a Gold Member.",
        "Neo Wallet Bonus: You have ₹15,000 active mock credits ready for payments."
      ];
      final upcoming = _userBookings.where((b) => b.status == 'Upcoming').toList();
      if (upcoming.isNotEmpty) {
        final last = upcoming.first;
        _notifications.insert(0, "Upcoming Ride: ${last.carBrand} ${last.carModel} is prepped for delivery at ${last.pickupLocation}.");
      }
    }

    notifyListeners();
  }

  void addNotification(String msg) {
    _notifications.insert(0, msg);
    notifyListeners();
  }

  void dismissNotification(int index) {
    if (index >= 0 && index < _notifications.length) {
      _notifications.removeAt(index);
      notifyListeners();
    }
  }

  Future<void> addWalletFunds(double amount) async {
    if (_currentUserEmail.isNotEmpty) {
      _walletBalance += amount;
      await _db.setWalletBalance(_currentUserEmail, _walletBalance);
      notifyListeners();
    }
  }

  Future<void> cancelBooking(String bookingId, String email) async {
    await _db.updateBookingStatus(bookingId, 'Cancelled');
    loadUserBookings(email);
  }

  void resetBooking() {
    _pickupDate = DateTime.now().add(const Duration(days: 1));
    _returnDate = DateTime.now().add(const Duration(days: 3));
    _hasInsurance = false;
    _appliedCoupon = null;
    _discountAmount = 0.0;
  }
}
