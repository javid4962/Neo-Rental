import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../controllers/splash_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _drawController;
  late Animation<double> _drawAnimation;

  @override
  void initState() {
    super.initState();
    _drawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _drawAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _drawController, curve: Curves.easeInOutCubic),
    );

    _drawController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final splashController = Provider.of<SplashController>(context, listen: false);
      splashController.handleStartupNavigation(context);
    });
  }

  @override
  void dispose() {
    _drawController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF070B11) : const Color(0xFF0F172A), // Premium midnight background
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Background subtle ambient lights
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              height: 300,
              width: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withOpacity(0.15),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              height: 250,
              width: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.secondary.withOpacity(0.1),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated car drawing
                CustomPaint(
                  size: const Size(280, 100),
                  painter: CarSilhouettePainter(progress: _drawAnimation),
                ),
                const SizedBox(height: 40),
                // Logo & text
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.electric_car_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'NEO RENTAL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 600.ms, duration: 600.ms).slideY(begin: 0.3, curve: Curves.easeOutBack),
                const SizedBox(height: 8),
                Text(
                  'DRIVE THE FUTURE, TODAY',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                  ),
                ).animate().fadeIn(delay: 1000.ms, duration: 500.ms),
              ],
            ),
          ),
          Positioned(
            bottom: 40,
            child: const SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white30),
              ),
            ),
          ).animate().fadeIn(delay: 1400.ms),
        ],
      ),
    );
  }
}

class CarSilhouettePainter extends CustomPainter {
  final Animation<double> progress;

  CarSilhouettePainter({required this.progress}) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF3B82F6) // Electric blue outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final path = Path();
    
    // Front bumper to rear bumper sports car outline coordinates
    // Drawn within (0,0) to (size.width, size.height)
    final w = size.width;
    final h = size.height;

    // Start at front splitter
    path.moveTo(w * 0.05, h * 0.75);
    // Front nose/hood line
    path.quadraticBezierTo(w * 0.1, h * 0.65, w * 0.2, h * 0.6);
    // Windshield
    path.quadraticBezierTo(w * 0.32, h * 0.28, w * 0.42, h * 0.25);
    // Roofline
    path.quadraticBezierTo(w * 0.52, h * 0.23, w * 0.65, h * 0.3);
    // Rear windshield slope
    path.quadraticBezierTo(w * 0.78, h * 0.42, w * 0.88, h * 0.53);
    // Spoiler
    path.lineTo(w * 0.94, h * 0.53);
    // Rear bumper drop
    path.lineTo(w * 0.95, h * 0.68);
    path.lineTo(w * 0.9, h * 0.75);

    // Rear wheel arch
    path.lineTo(w * 0.83, h * 0.75);
    path.arcToPoint(
      Offset(w * 0.71, h * 0.75),
      radius: Radius.circular(w * 0.06),
      clockwise: false,
    );

    // Side skirt (bottom chassis)
    path.lineTo(w * 0.32, h * 0.75);

    // Front wheel arch
    path.arcToPoint(
      Offset(w * 0.2, h * 0.75),
      radius: Radius.circular(w * 0.06),
      clockwise: false,
    );

    // Bottom front bumper
    path.lineTo(w * 0.05, h * 0.75);

    // Drawing wheel structures (circles)
    final wheelPaint = Paint()
      ..color = const Color(0xFF10B981) // Emerald Green wheel highlights
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Calculate total path metrics to draw progressively
    final Path currentPath = Path();
    for (final PathMetric metric in path.computeMetrics()) {
      final double extractLength = metric.length * progress.value;
      currentPath.addPath(
        metric.extractPath(0.0, extractLength),
        Offset.zero,
      );
    }

    canvas.drawPath(currentPath, paint);

    if (progress.value > 0.7) {
      final wheelProgress = (progress.value - 0.7) / 0.3;
      final rearWheelCenter = Offset(w * 0.77, h * 0.75);
      final frontWheelCenter = Offset(w * 0.26, h * 0.75);
      final wheelRadius = w * 0.055;

      // Draw outer tires
      canvas.drawCircle(rearWheelCenter, wheelRadius, wheelPaint..color = wheelPaint.color.withOpacity(wheelProgress));
      canvas.drawCircle(frontWheelCenter, wheelRadius, wheelPaint..color = wheelPaint.color.withOpacity(wheelProgress));

      // Draw inner rims
      canvas.drawCircle(rearWheelCenter, wheelRadius * 0.5, wheelPaint..strokeWidth = 1.0);
      canvas.drawCircle(frontWheelCenter, wheelRadius * 0.5, wheelPaint..strokeWidth = 1.0);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
