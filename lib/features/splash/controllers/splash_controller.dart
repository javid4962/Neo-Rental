import 'package:flutter/material.dart';
import '../../../database/database_service.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../../../core/routes/app_routes.dart';
import 'package:provider/provider.dart';

class SplashController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  Future<void> handleStartupNavigation(BuildContext context) async {
    // Wait for the splash animations to complete
    await Future.delayed(const Duration(milliseconds: 3200));

    if (!context.mounted) return;

    final onboardingCompleted = _db.getOnboardingCompleted();
    if (!onboardingCompleted) {
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
      return;
    }

    final authController = Provider.of<AuthController>(context, listen: false);
    if (authController.isLoggedIn) {
      Navigator.pushReplacementNamed(context, AppRoutes.mainShell);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }
}
