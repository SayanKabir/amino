import 'package:amino/domain/entities/meal_entry.dart';

abstract class MealPlanRepository {
  Future<List<MealEntry>> getPlannedMeals(DateTime date);
  Future<Map<DateTime, List<MealEntry>>> getWeekPlan(DateTime weekStart);
  Future<void> addPlannedMeal(MealEntry meal);
  Future<void> toggleConsumed(String mealId);
  Future<void> removePlannedMeal(String mealId);
}
