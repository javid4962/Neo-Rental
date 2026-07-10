import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:gap/gap.dart';
import '../../../models/car.dart';
import '../controllers/booking_controller.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';

class BookingScreen extends StatefulWidget {
  final Car car;

  const BookingScreen({super.key, required this.car});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _couponController = TextEditingController();
  final _dateFormatter = DateFormat('EEE, MMM dd, yyyy');
  String? _selectedAirportGate;
  String _selectedPaymentMethod = 'Credit/Debit Card';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BookingController>(context, listen: false).resetBooking();
    });
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _selectDates(BuildContext context, BookingController controller) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = now.add(const Duration(days: 1));
    final DateTime lastDate = now.add(const Duration(days: 90));

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: controller.pickupDate != null && controller.returnDate != null
          ? DateTimeRange(start: controller.pickupDate!, end: controller.returnDate!)
          : DateTimeRange(start: firstDate, end: firstDate.add(const Duration(days: 2))),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Theme.of(context).colorScheme.primary,
                  onPrimary: Colors.white,
                  surface: Theme.of(context).colorScheme.surface,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      controller.setDates(picked.start, picked.end);
    }
  }

  void _onApplyCoupon(BookingController controller) {
    final code = _couponController.text.trim();
    if (code.isEmpty) return;

    final baseCost = controller.calculateBaseCost(widget.car.pricePerDay);
    final success = controller.applyCoupon(code, baseCost);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Coupon applied successfully! 20% discount applied.'
              : 'Invalid or expired coupon code.',
        ),
        backgroundColor: success ? Colors.green : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _onConfirm(BookingController controller, String email) async {
    if (controller.pickupDate == null || controller.returnDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please specify your rental dates.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final isWallet = _selectedPaymentMethod == 'Neo Wallet';
    final grandTotal = controller.calculateTotal(widget.car.pricePerDay);
    if (isWallet && controller.walletBalance < grandTotal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Insufficient Neo Wallet balance. Please choose another payment method.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final booking = await controller.confirmBooking(widget.car, email, payWithWallet: isWallet);

    if (mounted) {
      if (booking != null) {
        Navigator.pushReplacementNamed(context, AppRoutes.bookingSuccess);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to confirm booking. Please try again.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final authController = Provider.of<AuthController>(context);
    final bookingController = Provider.of<BookingController>(context);
    final email = authController.currentUser?.email ?? '';

    final basePrice = widget.car.pricePerDay;
    final totalDays = bookingController.rentalDuration;
    final baseCost = bookingController.calculateBaseCost(basePrice);
    final insuranceCost = bookingController.calculateInsuranceCost();
    final grandTotal = bookingController.calculateTotal(basePrice);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Minimal Car Card summary
                  _buildCarSummary(theme),
                  const Gap(24),

                  // Dates Selector
                  const Text('Select Start Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Gap(10),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: 7,
                      itemBuilder: (context, index) {
                        final date = DateTime.now().add(Duration(days: index + 1));
                        final isSelected = bookingController.pickupDate != null &&
                            DateUtils.isSameDay(bookingController.pickupDate!, date);
                        
                        return GestureDetector(
                          onTap: () {
                            final duration = bookingController.rentalDuration;
                            bookingController.setDates(date, date.add(Duration(days: duration)));
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 65,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : (isDark ? theme.colorScheme.surface : Colors.grey[100]),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : (isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('E').format(date).toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white.withOpacity(0.8)
                                        : Colors.grey[500],
                                  ),
                                ),
                                const Gap(4),
                                Text(
                                  DateFormat('d').format(date),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : (isDark ? Colors.white : Colors.black87),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const Gap(20),

                  // Duration Stepper Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Rental Duration', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? theme.colorScheme.surface : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 16),
                              onPressed: () {
                                final currentDays = bookingController.rentalDuration;
                                if (currentDays > 1) {
                                  final pickup = bookingController.pickupDate ?? DateTime.now().add(const Duration(days: 1));
                                  bookingController.setDates(pickup, pickup.add(Duration(days: currentDays - 1)));
                                }
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(
                                '${bookingController.rentalDuration} Days',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 16),
                              onPressed: () {
                                final currentDays = bookingController.rentalDuration;
                                final pickup = bookingController.pickupDate ?? DateTime.now().add(const Duration(days: 1));
                                bookingController.setDates(pickup, pickup.add(Duration(days: currentDays + 1)));
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const Gap(24),

                  // Pickup Location dropdown
                  const Text('Pickup Location', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Gap(10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isDark ? theme.colorScheme.surface : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
                        width: 1.5,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: bookingController.pickupLocation.split(' - T').first,
                        isExpanded: true,
                        icon: Icon(Icons.location_on_outlined, color: theme.colorScheme.primary),
                        onChanged: (val) {
                          if (val != null) {
                            bookingController.setLocation(val);
                            setState(() {
                              _selectedAirportGate = null;
                            });
                          }
                        },
                        items: bookingController.pickupLocations.map((loc) {
                          return DropdownMenuItem(
                            value: loc,
                            child: Text(loc, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  if (bookingController.pickupLocation.contains('Airport')) ...[
                    const Gap(12),
                    const Text('Terminal Gate Delivery', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                    const Gap(8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ['T1 - Gate A3', 'T1 - Gate B5', 'T2 - Gate 10', 'T2 - Gate 14'].map((gate) {
                        final isSelected = _selectedAirportGate == gate;
                        return ChoiceChip(
                          label: Text(gate),
                          selected: isSelected,
                          selectedColor: theme.colorScheme.primary.withOpacity(0.2),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedAirportGate = gate;
                              });
                              final baseLoc = bookingController.pickupLocation.split(' - T').first;
                              bookingController.setLocation('$baseLoc - $gate');
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ],

                  const Gap(24),

                  // Insurance
                  const Text('Add Insurance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Gap(10),
                  SwitchListTile(
                    title: const Text('Premium Coverage', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('Full protection for ₹1200.00/day', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    value: bookingController.hasInsurance,
                    activeColor: theme.colorScheme.primary,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    tileColor: isDark ? theme.colorScheme.surface : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
                        width: 1.5,
                      ),
                    ),
                    onChanged: (val) => bookingController.toggleInsurance(val),
                  ),

                  const Gap(24),

                  // Coupon Section
                  const Text('Apply Coupon Code', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Gap(10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _couponController,
                          textCapitalization: TextCapitalization.characters,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            hintText: 'Enter Coupon (e.g. LUX20)',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            filled: true,
                            fillColor: isDark ? theme.colorScheme.surface : Colors.white,
                          ),
                        ),
                      ),
                      const Gap(12),
                      CustomButton(
                        text: 'Apply',
                        onPressed: () => _onApplyCoupon(bookingController),
                        width: 100,
                        height: 48,
                      ),
                    ],
                  ),
                  if (bookingController.appliedCoupon != null) ...[
                    const Gap(8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: theme.colorScheme.secondary.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_rounded, color: theme.colorScheme.secondary, size: 16),
                          const Gap(6),
                          Text(
                            'Coupon ${bookingController.appliedCoupon} active (-₹${bookingController.discountAmount.toStringAsFixed(0)})',
                            style: TextStyle(
                              color: theme.colorScheme.secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Gap(8),
                          GestureDetector(
                            onTap: () {
                              bookingController.removeCoupon();
                              _couponController.clear();
                            },
                            child: Icon(Icons.cancel, color: Colors.grey[600], size: 16),
                          ),
                        ],
                      ),
                    ).animate().scale(begin: const Offset(0.9, 0.9)),
                  ],

                  const Gap(24),

                  // Payment Method
                  const Text('Payment Method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Gap(10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? theme.colorScheme.surface : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
                        width: 1.5,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedPaymentMethod,
                        isExpanded: true,
                        icon: Icon(Icons.payment, color: theme.colorScheme.primary),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedPaymentMethod = val;
                            });
                          }
                        },
                        items: [
                          'Credit/Debit Card',
                          'UPI (GPay/PhonePe/BHIM)',
                          'Neo Wallet (Balance: ₹${bookingController.walletBalance.toStringAsFixed(0)})'
                        ].map((method) {
                          return DropdownMenuItem(
                            value: method.split(' (').first,
                            child: Text(method, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const Gap(24),

                  // Price Breakdown
                  const Text('Price Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Gap(12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? theme.colorScheme.surface : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildPriceRow(
                          'Rental Cost (₹${basePrice.toStringAsFixed(0)} x $totalDays days)',
                          baseCost,
                          theme,
                        ),
                        if (bookingController.hasInsurance) ...[
                          const Gap(12),
                          _buildPriceRow(
                            'Premium Insurance (₹1200.00 x $totalDays days)',
                            insuranceCost,
                            theme,
                          ),
                        ],
                        if (bookingController.appliedCoupon != null) ...[
                          const Gap(12),
                          _buildPriceRow(
                            'Discount (${bookingController.appliedCoupon})',
                            -bookingController.discountAmount,
                            theme,
                            isDiscount: true,
                          ),
                        ],
                        const Gap(16),
                        const Divider(),
                        const Gap(16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Amount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0.0, end: grandTotal),
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Text(
                                  '₹${value.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: theme.colorScheme.primary,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Sticky confirm button
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : Colors.white,
                  border: Border(
                    top: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[200]!),
                  ),
                ),
                child: CustomButton(
                  text: 'CONFIRM & BOOK RIDE',
                  isLoading: bookingController.isSaving,
                  onPressed: () => _onConfirm(bookingController, email),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarSummary(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? theme.colorScheme.surface : Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              widget.car.images.first,
              width: 100,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 100,
                height: 70,
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image, size: 28, color: Colors.grey),
              ),
            ),
          ),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.car.brand.toUpperCase(),
                  style: TextStyle(fontSize: 10, color: theme.colorScheme.primary, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                const Gap(2),
                Text(
                  widget.car.model,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Gap(4),
                Text(
                  '₹${widget.car.pricePerDay.toStringAsFixed(0)} / day',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double value, ThemeData theme, {bool isDiscount = false}) {
    final formatVal = isDiscount 
        ? '-₹${value.abs().toStringAsFixed(2)}' 
        : '₹${value.toStringAsFixed(2)}';
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: Colors.grey[500], fontWeight: FontWeight.w500),
        ),
        Text(
          formatVal,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDiscount ? theme.colorScheme.secondary : (theme.brightness == Brightness.dark ? Colors.white : Colors.black87),
          ),
        ),
      ],
    );
  }
}
