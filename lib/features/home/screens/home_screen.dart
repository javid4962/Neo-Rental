import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../controllers/car_controller.dart';
import '../../booking/controllers/booking_controller.dart';
import '../../../core/widgets/car_card.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/routes/app_routes.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onSearchTap;

  const HomeScreen({super.key, required this.onSearchTap});

  void _openNotificationsSheet(
    BuildContext context,
    BookingController controller,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            final list = controller.notifications;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: isDark ? theme.colorScheme.surface : Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const Gap(20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (list.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            for (int i = list.length - 1; i >= 0; i--) {
                              controller.dismissNotification(i);
                            }
                          },
                          child: const Text('Clear All'),
                        ),
                    ],
                  ),
                  const Gap(16),
                  if (list.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'You are all caught up!',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final item = list[index];
                          final isLicense = item.startsWith('Verify');
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              isLicense
                                  ? Icons.verified_user_rounded
                                  : Icons.info_outline_rounded,
                              color: isLicense
                                  ? Colors.amber
                                  : theme.colorScheme.primary,
                            ),
                            title: Text(
                              item,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.grey,
                              ),
                              onPressed: () =>
                                  controller.dismissNotification(index),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final authController = Provider.of<AuthController>(context);
    final carController = Provider.of<CarController>(context);
    final bookingController = Provider.of<BookingController>(context);

    final user = authController.currentUser;
    final userName = user?.fullName.split(' ').first ?? 'Guest';
    final profilePic = user?.profileImage;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting & Profile Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $userName 👋',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          'Ready to find your premium drive?',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Stack(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.notifications_none_rounded,
                                color: theme.colorScheme.primary,
                                size: 28,
                              ),
                              onPressed: () => _openNotificationsSheet(
                                context,
                                bookingController,
                              ),
                            ),
                            if (bookingController.activeNotificationCount > 0)
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.redAccent,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  child: Text(
                                    '${bookingController.activeNotificationCount}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const Gap(8),
                        GestureDetector(
                          onTap: () {
                            // Can trigger redirect to profile/bookings log
                          },
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: theme.colorScheme.primary.withOpacity(
                                  0.4,
                                ),
                                width: 2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 24,
                              backgroundColor: theme.colorScheme.primary
                                  .withOpacity(0.1),
                              backgroundImage: profilePic != null
                                  ? NetworkImage(profilePic) as ImageProvider
                                  : null,
                              child: profilePic == null
                                  ? Icon(
                                      Icons.person,
                                      color: theme.colorScheme.primary,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1),

              const Gap(24),

              // Mock Search Bar Tap-Trigger
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: GestureDetector(
                  onTap: onSearchTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? theme.colorScheme.surface : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.08)
                            : Colors.grey[200]!,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          color: theme.colorScheme.primary.withOpacity(0.7),
                        ),
                        const Gap(12),
                        Text(
                          'Search luxury brands, models...',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.tune_rounded,
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 150.ms, duration: 400.ms),

              const Gap(24),

              // Promotion Carousel banner
              SizedBox(
                height: 140,
                child: PageView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildPromoBanner(
                      context,
                      title: 'Weekend Escape',
                      offer: 'Get 20% off all Sports series',
                      code: 'DRIVE20',
                      color1: const Color(0xFF1E3A8A),
                      color2: const Color(0xFF3B82F6),
                    ),
                    _buildPromoBanner(
                      context,
                      title: 'Electric Summer',
                      offer: 'Flat ₹1000 discount on Tesla S',
                      code: 'WELCOME10',
                      color1: const Color(0xFF064E3B),
                      color2: const Color(0xFF10B981),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 250.ms),

              const Gap(24),

              // Categories Header & Chips
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'Categories',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Gap(12),
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  itemCount: carController.categories.length,
                  itemBuilder: (context, index) {
                    final cat = carController.categories[index];
                    final isSelected = carController.selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: CategoryChip(
                        label: cat,
                        isSelected: isSelected,
                        onTap: () => carController.setCategory(cat),
                        icon: _getCategoryIcon(cat),
                      ),
                    );
                  },
                ),
              ).animate().fadeIn(delay: 350.ms),

              const Gap(24),

              // Featured Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Featured Vehicles',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: onSearchTap,
                      child: const Text('See All'),
                    ),
                  ],
                ),
              ),
              const Gap(12),
              SizedBox(
                height: 330,
                child: carController.filteredCars.isEmpty
                    ? Center(
                        child: Text(
                          'No vehicles found in this category.',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      )
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        itemCount: carController.filteredCars.length,
                        itemBuilder: (context, index) {
                          final car = carController.filteredCars[index];
                          return CarCard(car: car, isHorizontal: true)
                              .animate()
                              .fadeIn(duration: 400.ms, delay: (index * 100).ms)
                              .slideX(begin: 0.1);
                        },
                      ),
              ),

              // Recently Viewed Section
              if (carController.recentlyViewed.isNotEmpty) ...[
                const Gap(24),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    'Recently Viewed',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const Gap(12),
                SizedBox(
                  height: 150,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    itemCount: carController.recentlyViewed.length,
                    itemBuilder: (context, index) {
                      final car = carController.recentlyViewed[index];
                      return Container(
                        width: 300,
                        margin: const EdgeInsets.only(right: 16),
                        child: CarCard(car: car, isHorizontal: false),
                      );
                    },
                  ),
                ),
              ],

              const Gap(24),

              // Popular Section
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'Popular Choices',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Gap(16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: carController.allCars.take(4).length,
                  itemBuilder: (context, index) {
                    final car = carController.allCars[index];
                    return CarCard(car: car, isHorizontal: false)
                        .animate()
                        .fadeIn(duration: 400.ms, delay: (index * 100).ms)
                        .slideY(begin: 0.1);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromoBanner(
    BuildContext context, {
    required String title,
    required String offer,
    required String code,
    required Color color1,
    required Color color2,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [color1, color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Background graphic
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.stars_rounded,
              size: 150,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const Gap(6),
                Text(
                  offer,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Gap(12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white38),
                  ),
                  child: Text(
                    'Code: $code',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget? _getCategoryIcon(String cat) {
    switch (cat) {
      case 'All':
        return const Icon(Icons.grid_view);
      case 'Electric':
        return const Icon(Icons.bolt);
      case 'Sports':
        return const Icon(Icons.sports_score);
      case 'SUV':
        return const Icon(Icons.minor_crash);
      case 'Luxury':
        return const Icon(Icons.stars);
      default:
        return null;
    }
  }
}
