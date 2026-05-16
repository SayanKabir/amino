import 'package:flutter/material.dart';
import 'package:amino/core/constants/app_colors.dart';
import 'package:amino/core/utils/date_utils.dart';
import 'package:amino/domain/entities/meal_entry.dart';
import 'package:amino/presentation/widgets/bouncy_tap.dart';
import 'package:amino/presentation/widgets/glass_card.dart';

class MealTile extends StatelessWidget {
  final MealEntry meal;
  final VoidCallback? onTap;
  final VoidCallback? onToggleConsumed;
  final VoidCallback? onDismiss;

  const MealTile({
    super.key,
    required this.meal,
    this.onTap,
    this.onToggleConsumed,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Row(
          children: [
            GestureDetector(
              onTap: onToggleConsumed,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: meal.isConsumed
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: meal.isConsumed
                        ? AppColors.primary
                        : AppColors.glassBorder,
                    width: 1.5,
                  ),
                ),
                child: meal.isConsumed
                    ? const Icon(Icons.check_rounded, size: 18, color: AppColors.primary)
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.displayName,
                    style: TextStyle(
                      color: meal.isConsumed ? AppColors.textSecondary : AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      decoration: meal.isConsumed ? TextDecoration.lineThrough : null,
                      decorationColor: AppColors.textTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        AminoDateUtils.formatTime(meal.timestamp),
                        style: const TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                      if (meal.mealType != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.protein.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            meal.mealType!,
                            style: const TextStyle(color: AppColors.protein, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                      if (meal.isPlanned) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.carbs.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Planned',
                            style: TextStyle(color: AppColors.carbs, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.calories.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${meal.calories.toInt()} kcal',
                style: const TextStyle(
                  color: AppColors.calories,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
