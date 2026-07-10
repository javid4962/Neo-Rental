import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/custom_button.dart';

class BookingSuccessScreen extends StatefulWidget {
  const BookingSuccessScreen({super.key});

  @override
  State<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends State<BookingSuccessScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _checkProgress;
  late Animation<double> _particleProgress;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _checkProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _particleProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.5, 1.0, curve: Curves.decelerate),
      ),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                // Animated canvas success indicator
                Center(
                  child: CustomPaint(
                    size: const Size(180, 180),
                    painter: CheckmarkExplosionPainter(
                      checkProgress: _checkProgress,
                      particleProgress: _particleProgress,
                      color: theme.colorScheme.secondary, // Emerald green
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Success Text Headers
                const Text(
                      'Booking Confirmed!',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    )
                    .animate()
                    .fadeIn(delay: 500.ms, duration: 400.ms)
                    .slideY(begin: 0.2),
                const SizedBox(height: 12),
                Text(
                  'Your premium ride is reserved and ready. You can inspect invoice details under your bookings records.',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 700.ms, duration: 400.ms),

                const SizedBox(height: 60),

                // Home navigation button
                CustomButton(
                      text: 'BACK TO DASHBOARD',
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.mainShell,
                          (route) => false,
                        );
                      },
                    )
                    .animate()
                    .fadeIn(delay: 900.ms)
                    .scale(begin: const Offset(0.95, 0.95)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CheckmarkExplosionPainter extends CustomPainter {
  final Animation<double> checkProgress;
  final Animation<double> particleProgress;
  final Color color;

  CheckmarkExplosionPainter({
    required this.checkProgress,
    required this.particleProgress,
    required this.color,
  }) : super(repaint: Listenable.merge([checkProgress, particleProgress]));

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = size.width * 0.25;

    final circlePaint = Paint()
      ..color = color.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    final checkPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;

    // 1. Draw green backing circle (scales up)
    if (checkProgress.value > 0) {
      canvas.drawCircle(
        Offset(cx, cy),
        radius * checkProgress.value,
        circlePaint,
      );
      canvas.drawCircle(
        Offset(cx, cy),
        radius * checkProgress.value,
        ringPaint,
      );
    }

    // 2. Draw animated checkmark
    if (checkProgress.value > 0.3) {
      final checkStartProgress = (checkProgress.value - 0.3) / 0.7;
      final path = Path();

      // Starting offset of checkmark inside circle
      final start = Offset(cx - radius * 0.4, cy);
      final turn = Offset(cx - radius * 0.1, cy + radius * 0.3);
      final end = Offset(cx + radius * 0.45, cy - radius * 0.3);

      path.moveTo(start.dx, start.dy);
      path.lineTo(turn.dx, turn.dy);
      path.lineTo(end.dx, end.dy);

      final currentPath = Path();
      for (final PathMetric metric in path.computeMetrics()) {
        currentPath.addPath(
          metric.extractPath(0.0, metric.length * checkStartProgress),
          Offset.zero,
        );
      }
      canvas.drawPath(currentPath, checkPaint);
    }

    // 3. Draw explosion particles (after checkmark starts finishing)
    if (particleProgress.value > 0) {
      final pCount = 8;
      final pRadiusStart = radius * 1.1;
      final pRadiusEnd = radius * 1.8;
      final maxPSize = 4.0;

      final particlePaint = Paint()
        ..color = color.withOpacity(1.0 - particleProgress.value)
        ..style = PaintingStyle.fill;

      for (int i = 0; i < pCount; i++) {
        final angle = (i * 2 * pi) / pCount;
        final currentRadius =
            pRadiusStart + (pRadiusEnd - pRadiusStart) * particleProgress.value;

        final px = cx + cos(angle) * currentRadius;
        final py = cy + sin(angle) * currentRadius;
        final currentSize = maxPSize * (1.0 - particleProgress.value);

        canvas.drawCircle(Offset(px, py), currentSize, particlePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
