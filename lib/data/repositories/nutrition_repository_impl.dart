import 'dart:typed_data';

import 'package:amino/core/utils/date_utils.dart';
import 'package:amino/data/models/meal_entry_model.dart';
import 'package:amino/data/models/nutritional_data_model.dart';
import 'package:amino/data/services/gemini_api_service.dart';
import 'package:amino/data/services/hive_service.dart';
import 'package:amino/domain/entities/meal_entry.dart';
import 'package:amino/domain/entities/nutritional_data.dart';
import 'package:amino/domain/repositories/nutrition_repository.dart';

class NutritionRepositoryImpl implements NutritionRepository {
  final HiveService _hiveService;
  final GeminiApiService _geminiService;

  NutritionRepositoryImpl({
    required HiveService hiveService,
    required GeminiApiService geminiService,
  })  : _hiveService = hiveService,
        _geminiService = geminiService;

  @override
  Future<List<MealEntry>> getMealsForDate(DateTime date) async {
    final dateKey = AminoDateUtils.formatDateKey(date);
    final meals = _hiveService.mealEntries.values
        .where((model) =>
            AminoDateUtils.formatDateKey(model.timestamp) == dateKey)
        .map((model) => model.toEntity())
        .toList();

    meals.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return meals;
  }

  @override
  Future<MealEntry> getMealById(String id) async {
    final model = _hiveService.mealEntries.values.firstWhere(
      (m) => m.id == id,
    );
    return model.toEntity();
  }

  @override
  Future<void> addMeal(MealEntry meal) async {
    final model = MealEntryModel.fromEntity(meal);
    await _hiveService.mealEntries.put(meal.id, model);
  }

  @override
  Future<void> updateMeal(MealEntry meal) async {
    final model = MealEntryModel.fromEntity(meal);
    await _hiveService.mealEntries.put(meal.id, model);
  }

  @override
  Future<void> deleteMeal(String id) async {
    await _hiveService.mealEntries.delete(id);
  }

  @override
  Future<NutritionalData> analyzeImage(Uint8List imageBytes) async {
    return await _geminiService.analyzeImage(imageBytes);
  }

  @override
  Future<NutritionalData> parseNaturalLanguage(String text) async {
    final cached = await getCachedNlpResult(text);
    if (cached != null) return cached;

    final result = await _geminiService.parseNaturalLanguage(text);
    await cacheNlpResult(text, result);
    return result;
  }

  @override
  Future<NutritionalData?> getCachedNlpResult(String text) async {
    final key = text.toLowerCase().trim();
    final cached = _hiveService.nlpCache.get(key);
    return cached?.toEntity();
  }

  @override
  Future<void> cacheNlpResult(String text, NutritionalData data) async {
    final key = text.toLowerCase().trim();
    final model = NutritionalDataModel.fromEntity(data);
    await _hiveService.nlpCache.put(key, model);
  }
}
