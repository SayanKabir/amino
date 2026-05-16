import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:amino/core/constants/app_colors.dart';

class FluidFillWidget extends StatefulWidget {
  final double fillPercentage;
  final double width;
  final double height;
  final int currentMl;
  final int goalMl;

  const FluidFillWidget({
    super.key,
    required this.fillPercentage,
    this.width = 140,
    this.height = 200,
    required this.currentMl,
    required this.goalMl,
  });

  @override
  State<FluidFillWidget> createState() => _FluidFillWidgetState();
}

class _FluidFillWidgetState extends State<FluidFillWidget>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _fillController;
  late Animation<double> _fillAnimation;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fillAnimation = Tween<double>(
      begin: 0,
      end: widget.fillPercentage.clamp(0.0, 1.0),
    ).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeOutBack),
    );

    _fillController.forward();
  }

  @override
  void didUpdateWidget(FluidFillWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fillPercentage != widget.fillPercentage) {
      _fillAnimation = Tween<double>(
        begin: _fillAnimation.value,
        end: widget.fillPercentage.clamp(0.0, 1.0),
      ).animate(
        CurvedAnimation(parent: _fillController, curve: Curves.easeOutBack),
      );
      _fillController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_waveController, _fillController]),
      builder: (context, child) {
        return SizedBox(
          width: widget.width,
          height: widget.height,
          child: CustomPaint(
            painter: _FluidPainter(
              fillLevel: _fillAnimation.value,
              wavePhase: _waveController.value,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${widget.currentMl}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '/ ${widget.goalMl} ml',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FluidPainter extends CustomPainter {
  final double fillLevel;
  final double wavePhase;

  _FluidPainter({
    required this.fillLevel,
    required this.wavePhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final borderRadius = size.width * 0.2;
    final clipRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );
    canvas.clipRRect(clipRect);

    // Background
    final bgPaint = Paint()
      ..color = AppColors.water.withValues(alpha: 0.08);
    canvas.drawRRect(clipRect, bgPaint);

    // Border
    final borderPaint = Paint()
      ..color = AppColors.water.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(clipRect, borderPaint);

    if (fillLevel <= 0) return;

    final fillHeight = size.height * fillLevel;
    final waterTop = size.height - fillHeight;

    // Wave path
    final wavePath = Path();
    const waveAmplitude = 6.0;
    const waveFrequency = 2.0;

    wavePath.moveTo(0, waterTop);
    for (double x = 0; x <= size.width; x++) {
      final y = waterTop +
          waveAmplitude *
              math.sin(
                  (x / size.width * waveFrequency * 2 * math.pi) +
                      (wavePhase * 2 * math.pi));
      wavePath.lineTo(x, y);
    }
    wavePath.lineTo(size.width, size.height);
    wavePath.lineTo(0, size.height);
    wavePath.close();

    // Gradient fill
    final waterPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.water.withValues(alpha: 0.6),
          AppColors.waterDeep.withValues(alpha: 0.9),
        ],
      ).createShader(Rect.fromLTWH(0, waterTop, size.width, fillHeight));

    canvas.drawPath(wavePath, waterPaint);

    // Second wave layer for depth
    final wave2Path = Path();
    wave2Path.moveTo(0, waterTop);
    for (double x = 0; x <= size.width; x++) {
      final y = waterTop +
          (waveAmplitude * 0.6) *
              math.sin(
                  (x / size.width * waveFrequency * 2 * math.pi) +
                      (wavePhase * 2 * math.pi) +
                      math.pi * 0.7);
      wave2Path.lineTo(x, y);
    }
    wave2Path.lineTo(size.width, size.height);
    wave2Path.lineTo(0, size.height);
    wave2Path.close();

    final wave2Paint = Paint()
      ..color = AppColors.water.withValues(alpha: 0.15);
    canvas.drawPath(wave2Path, wave2Paint);

    // Glow at the top of the water
    final glowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.water.withValues(alpha: 0.4),
          AppColors.water.withValues(alpha: 0.0),
        ],
      ).createShader(
          Rect.fromLTWH(0, waterTop - 10, size.width, 20));

    canvas.drawRect(
      Rect.fromLTWH(0, waterTop - 5, size.width, 10),
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _FluidPainter oldDelegate) {
    return oldDelegate.fillLevel != fillLevel ||
        oldDelegate.wavePhase != wavePhase;
  }
}
