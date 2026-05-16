import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:amino/core/constants/app_colors.dart';
import 'package:amino/core/constants/app_dimensions.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurIntensity;
  final Color? borderColor;
  final Color? fillColor;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = AppDimensions.radiusMd,
    this.blurIntensity = AppColors.glassBlur,
    this.borderColor,
    this.fillColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: blurIntensity,
            sigmaY: blurIntensity,
          ),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: padding ??
                  const EdgeInsets.all(AppDimensions.cardPadding),
              decoration: BoxDecoration(
                color: fillColor ?? AppColors.glass,
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(
                  color: borderColor ?? AppColors.glassBorder,
                  width: AppDimensions.cardBorderWidth,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
