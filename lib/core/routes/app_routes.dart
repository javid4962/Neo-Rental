import 'package:flutter/material.dart';
import '../../models/car.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/authentication/screens/signup_screen.dart';
import '../../features/home/screens/navigation_shell.dart';
import '../../features/car_details/screens/car_details_screen.dart';
import '../../features/booking/screens/booking_screen.dart';
import '../../features/booking/screens/booking_success_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String mainShell = '/main-shell';
  static const String carDetails = '/car-details';
  static const String booking = '/booking';
  static const String bookingSuccess = '/booking-success';
  static const String editProfile = '/edit-profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fadeRoute(const SplashScreen(), settings);
      case onboarding:
        return _fadeRoute(const OnboardingScreen(), settings);
      case login:
        return _fadeRoute(const LoginScreen(), settings);
      case signup:
        return _fadeRoute(const SignupScreen(), settings);
      case mainShell:
        return _fadeRoute(const NavigationShell(), settings);
      case carDetails:
        final car = settings.arguments as Car;
        return _slideRoute(CarDetailsScreen(car: car), settings, const Offset(1.0, 0.0)); // slide from right
      case booking:
        final car = settings.arguments as Car;
        return _slideRoute(BookingScreen(car: car), settings, const Offset(0.0, 1.0)); // slide from bottom
      case bookingSuccess:
        return _fadeRoute(const BookingSuccessScreen(), settings);
      case editProfile:
        return _slideRoute(const EditProfileScreen(), settings, const Offset(0.0, 1.0)); // slide from bottom
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }

  static PageRouteBuilder _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static PageRouteBuilder _slideRoute(Widget page, RouteSettings settings, Offset beginOffset) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(begin: beginOffset, end: Offset.zero).chain(
          CurveTween(curve: Curves.easeOutCubic),
        );
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }
}
