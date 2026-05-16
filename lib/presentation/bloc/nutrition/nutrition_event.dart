import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:amino/domain/entities/meal_entry.dart';

abstract class NutritionEvent extends Equatable {
  const NutritionEvent();
  @override
  List<Object?> get props => [];
}

class LoadDailyNutrition extends NutritionEvent {
  final DateTime date;
  const LoadDailyNutrition(this.date);
  @override
  List<Object?> get props => [date];
}

class ScanMealImage extends NutritionEvent {
  final Uint8List imageBytes;
  final String? imagePath;
  const ScanMealImage(this.imageBytes, {this.imagePath});
  @override
  List<Object?> get props => [imageBytes, imagePath];
}

class ParseMealText extends NutritionEvent {
  final String text;
  const ParseMealText(this.text);
  @override
  List<Object?> get props => [text];
}

class SaveScannedMeal extends NutritionEvent {
  final double calories;
  final double protein;
  final double carbs;
  final double fiber;
  final List<String> foodItems;
  final String? imagePath;
  final String? rawText;

  const SaveScannedMeal({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fiber,
    required this.foodItems,
    this.imagePath,
    this.rawText,
  });

  @override
  List<Object?> get props => [calories, protein, carbs, fiber, foodItems];
}

class DeleteMealEntry extends NutritionEvent {
  final String mealId;
  const DeleteMealEntry(this.mealId);
  @override
  List<Object?> get props => [mealId];
}

class ToggleMealConsumed extends NutritionEvent {
  final String mealId;
  const ToggleMealConsumed(this.mealId);
  @override
  List<Object?> get props => [mealId];
}

class ResetScanState extends NutritionEvent {
  const ResetScanState();
}

class UpdateMealEntry extends NutritionEvent {
  final MealEntry meal;
  const UpdateMealEntry(this.meal);
  @override
  List<Object?> get props => [meal];
}
