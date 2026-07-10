import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../../booking/controllers/booking_controller.dart';
import '../../settings/screens/settings_screen.dart';
import '../../../core/routes/app_routes.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _onLogout(BuildContext context, AuthController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out of Neo Rental?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await controller.logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                );
              }
            },
            child: const Text('LOGOUT', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _onUploadLicenseMock(BuildContext context, AuthController authController) {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController(text: authController.currentUser?.drivingLicense ?? '');
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Enter Driving License'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Provide a mock driver license identifier to verify your profile account.'),
              const Gap(16),
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'License Number',
                  hintText: 'DL-987654321',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () async {
                final licenseNum = controller.text.trim();
                if (licenseNum.isNotEmpty) {
                  Navigator.pop(context);
                  await authController.updateProfile(
                    name: authController.currentUser?.fullName ?? '',
                    phone: authController.currentUser?.phoneNumber ?? '',
                    drivingLicense: licenseNum,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Mock Driving License Saved!')),
                    );
                  }
                }
              },
              child: const Text('SAVE'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final authController = Provider.of<AuthController>(context);
    final bookingController = Provider.of<BookingController>(context);
    
    final user = authController.currentUser;
    final totalRides = bookingController.userBookings.length;

    final hasLicense = user?.drivingLicense != null && user!.drivingLicense!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Panel'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          physics: const BouncingScrollPhysics(),
          children: [
            // User Avatar Card
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.colorScheme.primary, width: 3),
                    ),
                    child: CircleAvatar(
                      radius: 54,
                      backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                      backgroundImage: user?.profileImage != null
                          ? NetworkImage(user!.profileImage!) as ImageProvider
                          : null,
                      child: user?.profileImage == null
                          ? Icon(Icons.person, size: 48, color: theme.colorScheme.primary)
                          : null,
                    ),
                  ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                  const Gap(16),
                  Text(
                    user?.fullName ?? 'Guest User',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Gap(4),
                  Text(
                    user?.email ?? 'guest@example.com',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            const Gap(32),

            // Statistics Row
            Row(
              children: [
                _buildStatCard('Total Bookings', '$totalRides', Icons.calendar_today_rounded, theme),
                const Gap(16),
                _buildStatCard('User Tier', bookingController.userTier, Icons.stars_rounded, theme),
              ],
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
            const Gap(24),

            // Neo Wallet & Rewards Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark 
                      ? [const Color(0xFF1E1B4B), const Color(0xFF311042)] 
                      : [const Color(0xFFE0E7FF), const Color(0xFFF3E8FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'NEO WALLET & REWARDS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: Colors.grey,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          bookingController.userTier.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Gap(16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Wallet Balance',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const Gap(4),
                          Text(
                            '₹${bookingController.walletBalance.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Loyalty Points',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const Gap(4),
                          Row(
                            children: [
                              Icon(Icons.stars_rounded, color: Colors.amber[600], size: 20),
                              const Gap(4),
                              Text(
                                '${bookingController.loyaltyPoints} pts',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Gap(16),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () {
                            bookingController.addWalletFunds(5000);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Added ₹5,000 mock funds to Neo Wallet!'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_circle_outline, size: 16),
                          label: const Text('Add Mock Cash (₹5000)', style: TextStyle(fontSize: 12)),
                          style: TextButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),
            const Gap(24),

            // Driving License Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? theme.colorScheme.surface : Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Driving License Status',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (hasLicense ? Colors.green : Colors.amber).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          hasLicense ? 'VERIFIED' : 'PENDING',
                          style: TextStyle(
                            color: hasLicense ? Colors.green : Colors.amber,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Gap(12),
                  Text(
                    hasLicense
                        ? 'License ID: ${user.drivingLicense}'
                        : 'Verify your driving credentials before embarking on key rentals.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  const Gap(16),
                  ElevatedButton(
                    onPressed: () => _onUploadLicenseMock(context, authController),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                      foregroundColor: theme.colorScheme.primary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(hasLicense ? 'EDIT LICENSE ID' : 'VERIFY NOW'),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 350.ms),

            const Gap(32),

            // Profile menu items
            _buildProfileTile(
              Icons.edit_outlined,
              'Edit Profile',
              'Update details, name, or phone numbers',
              theme,
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.editProfile);
              },
            ),
            _buildProfileTile(
              Icons.tune_outlined,
              'App Settings',
              'Adjust system theme mode or toggles',
              theme,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            _buildProfileTile(
              Icons.logout_rounded,
              'Logout Account',
              'Sign out of this user session',
              theme,
              onTap: () => _onLogout(context, authController),
              isDestructive: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? theme.colorScheme.surface : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 24),
            const Gap(12),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Gap(2),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTile(
    IconData icon,
    String label,
    String description,
    ThemeData theme, {
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final fgColor = isDestructive ? Colors.redAccent : (theme.brightness == Brightness.dark ? Colors.white : Colors.black87);
    final iconColor = isDestructive ? Colors.redAccent : theme.colorScheme.primary;

    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: iconColor),
          title: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: fgColor)),
          subtitle: Text(description, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
          trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
          onTap: onTap,
        ),
        const Divider(),
      ],
    );
  }
}
