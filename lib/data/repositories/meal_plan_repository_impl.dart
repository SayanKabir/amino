import 'package:amino/core/utils/date_utils.dart';
import 'package:amino/data/models/meal_entry_model.dart';
import 'package:amino/data/services/hive_service.dart';
import 'package:amino/domain/entities/meal_entry.dart';
import 'package:amino/domain/repositories/meal_plan_repository.dart';

class MealPlanRepositoryImpl implements MealPlanRepository {
  final HiveService _hiveService;

  MealPlanRepositoryImpl({required HiveService hiveService})
      : _hiveService = hiveService;

  @override
  Future<List<MealEntry>> getPlannedMeals(DateTime date) async {
    final dateKey = AminoDateUtils.formatDateKey(date);
    final meals = _hiveService.mealEntries.values
        .where((model) =>
            model.isPlanned &&
            AminoDateUtils.formatDateKey(model.timestamp) == dateKey)
        .map((model) => model.toEntity())
        .toList();

    meals.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return meals;
  }

  @override
  Future<Map<DateTime, List<MealEntry>>> getWeekPlan(
      DateTime weekStart) async {
    final weekDays = AminoDateUtils.getWeekDays(weekStart);
    final result = <DateTime, List<MealEntry>>{};

    for (final day in weekDays) {
      result[AminoDateUtils.dateOnly(day)] = await getPlannedMeals(day);
    }

    return result;
  }

  @override
  Future<void> addPlannedMeal(MealEntry meal) async {
    final planned = meal.copyWith(isPlanned: true);
    final model = MealEntryModel.fromEntity(planned);
    await _hiveService.mealEntries.put(planned.id, model);
  }

  @override
  Future<void> toggleConsumed(String mealId) async {
    final model = _hiveService.mealEntries.get(mealId);
    if (model != null) {
      model.isConsumed = !model.isConsumed;
      await _hiveService.mealEntries.put(mealId, model);
    }
  }

  @override
  Future<void> removePlannedMeal(String mealId) async {
    await _hiveService.mealEntries.delete(mealId);
  }
}
