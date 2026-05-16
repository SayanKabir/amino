import 'dart:typed_data';

import 'package:amino/domain/entities/meal_entry.dart';
import 'package:amino/domain/entities/nutritional_data.dart';

abstract class NutritionRepository {
  Future<List<MealEntry>> getMealsForDate(DateTime date);
  Future<MealEntry> getMealById(String id);
  Future<void> addMeal(MealEntry meal);
  Future<void> updateMeal(MealEntry meal);
  Future<void> deleteMeal(String id);
  Future<NutritionalData> analyzeImage(Uint8List imageBytes);
  Future<NutritionalData> parseNaturalLanguage(String text);
  Future<NutritionalData?> getCachedNlpResult(String text);
  Future<void> cacheNlpResult(String text, NutritionalData data);
}
