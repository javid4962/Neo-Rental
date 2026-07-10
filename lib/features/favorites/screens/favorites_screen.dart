import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../controllers/favorites_controller.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../../../core/widgets/car_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/routes/app_routes.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthController>(context, listen: false);
      final email = auth.currentUser?.email ?? '';
      if (email.isNotEmpty) {
        Provider.of<FavoritesController>(context, listen: false).loadFavorites(email);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final authController = Provider.of<AuthController>(context);
    final favController = Provider.of<FavoritesController>(context);
    final email = authController.currentUser?.email ?? '';

    final favoritesList = favController.favorites;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: SafeArea(
        child: favoritesList.isEmpty
            ? EmptyState(
                icon: Icons.favorite_border_rounded,
                title: 'No Favorites Yet',
                description: 'Explore the luxury catalog and tap the heart icon on your favorite vehicles to save them here.',
                buttonText: 'EXPLORE FLEET',
                onButtonPressed: () {
                  // Direct back to main shell (which resets to home screen)
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.mainShell,
                    (route) => false,
                  );
                },
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                physics: const BouncingScrollPhysics(),
                itemCount: favoritesList.length,
                itemBuilder: (context, index) {
                  final car = favoritesList[index];
                  return CarCard(car: car, isHorizontal: false)
                      .animate()
                      .fadeIn(duration: 350.ms, delay: (index * 80).ms)
                      ..slideY(begin: 0.05);
                },
              ),
      ),
    );
  }
}
