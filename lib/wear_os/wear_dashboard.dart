import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:amino/core/constants/app_colors.dart';

class WearDashboard extends StatelessWidget {
  final double calories;
  final double calorieGoal;
  final double protein;
  final double proteinGoal;
  final double carbs;
  final double carbsGoal;
  final int waterMl;
  final int waterGoalMl;
  final VoidCallback? onWaterTap;

  const WearDashboard({
    super.key,
    this.calories = 0,
    this.calorieGoal = 2000,
    this.protein = 0,
    this.proteinGoal = 150,
    this.carbs = 0,
    this.carbsGoal = 250,
    this.waterMl = 0,
    this.waterGoalMl = 3000,
    this.onWaterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SizedBox(
          width: 200,
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer ring - Calories
              CustomPaint(
                size: const Size(190, 190),
                painter: _WearRingPainter(
                  progress: calorieGoal > 0 ? (calories / calorieGoal).clamp(0.0, 1.0) : 0,
                  color: AppColors.calories,
                  strokeWidth: 8,
                ),
              ),
              // Middle ring - Protein
              CustomPaint(
                size: const Size(160, 160),
                painter: _WearRingPainter(
                  progress: proteinGoal > 0 ? (protein / proteinGoal).clamp(0.0, 1.0) : 0,
                  color: AppColors.protein,
                  strokeWidth: 8,
                ),
              ),
              // Inner ring - Carbs
              CustomPaint(
                size: const Size(130, 130),
                painter: _WearRingPainter(
                  progress: carbsGoal > 0 ? (carbs / carbsGoal).clamp(0.0, 1.0) : 0,
                  color: AppColors.carbs,
                  strokeWidth: 8,
                ),
              ),
              // Center content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${calories.toInt()}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'kcal',
                    style: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              // Water button at bottom
              Positioned(
                bottom: 8,
                child: GestureDetector(
                  onTap: onWaterTap,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.water.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.water.withValues(alpha: 0.5)),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: AppColors.water,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WearRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _WearRingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _WearRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
