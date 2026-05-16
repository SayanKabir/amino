import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:amino/domain/entities/meal_entry.dart';
import 'package:amino/domain/repositories/nutrition_repository.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_event.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_state.dart';

class NutritionBloc extends Bloc<NutritionEvent, NutritionState> {
  final NutritionRepository _repository;
  final _uuid = const Uuid();
  DateTime _currentDate = DateTime.now();

  NutritionBloc({required NutritionRepository repository})
      : _repository = repository,
        super(NutritionInitial()) {
    on<LoadDailyNutrition>(_onLoadDaily);
    on<ScanMealImage>(_onScanImage);
    on<ParseMealText>(_onParseMealText);
    on<SaveScannedMeal>(_onSaveScanned);
    on<DeleteMealEntry>(_onDelete);
    on<ToggleMealConsumed>(_onToggleConsumed);
    on<ResetScanState>(_onResetScan);
    on<UpdateMealEntry>(_onUpdateMeal);
  }

  Future<void> _onLoadDaily(
    LoadDailyNutrition event,
    Emitter<NutritionState> emit,
  ) async {
    emit(NutritionLoading());
    try {
      _currentDate = event.date;
      final meals = await _repository.getMealsForDate(event.date);
      emit(_buildLoadedState(meals, event.date));
    } catch (e) {
      emit(NutritionError(e.toString()));
    }
  }

  Future<void> _onScanImage(
    ScanMealImage event,
    Emitter<NutritionState> emit,
  ) async {
    emit(NutritionScanInProgress());
    try {
      final data = await _repository.analyzeImage(event.imageBytes);
      emit(NutritionScanResult(
        data: data,
        imagePath: event.imagePath,
      ));
    } catch (e) {
      emit(NutritionError('Failed to analyze image: ${e.toString()}'));
    }
  }

  Future<void> _onParseMealText(
    ParseMealText event,
    Emitter<NutritionState> emit,
  ) async {
    emit(NutritionScanInProgress());
    try {
      final data = await _repository.parseNaturalLanguage(event.text);
      emit(NutritionScanResult(
        data: data,
        rawText: event.text,
      ));
    } catch (e) {
      emit(NutritionError('Failed to parse input: ${e.toString()}'));
    }
  }

  Future<void> _onSaveScanned(
    SaveScannedMeal event,
    Emitter<NutritionState> emit,
  ) async {
    try {
      final meal = MealEntry(
        id: _uuid.v4(),
        timestamp: DateTime.now(),
        imagePath: event.imagePath,
        rawText: event.rawText,
        calories: event.calories,
        protein: event.protein,
        carbs: event.carbs,
        fiber: event.fiber,
        foodItems: event.foodItems,
        isConsumed: true,
      );

      await _repository.addMeal(meal);
      add(LoadDailyNutrition(_currentDate));
    } catch (e) {
      emit(NutritionError(e.toString()));
    }
  }

  Future<void> _onDelete(
    DeleteMealEntry event,
    Emitter<NutritionState> emit,
  ) async {
    try {
      await _repository.deleteMeal(event.mealId);
      add(LoadDailyNutrition(_currentDate));
    } catch (e) {
      emit(NutritionError(e.toString()));
    }
  }

  Future<void> _onToggleConsumed(
    ToggleMealConsumed event,
    Emitter<NutritionState> emit,
  ) async {
    try {
      final meal = await _repository.getMealById(event.mealId);
      final updated = meal.copyWith(isConsumed: !meal.isConsumed);
      await _repository.updateMeal(updated);
      add(LoadDailyNutrition(_currentDate));
    } catch (e) {
      emit(NutritionError(e.toString()));
    }
  }

  void _onResetScan(
    ResetScanState event,
    Emitter<NutritionState> emit,
  ) {
    emit(NutritionInitial());
  }

  Future<void> _onUpdateMeal(
    UpdateMealEntry event,
    Emitter<NutritionState> emit,
  ) async {
    try {
      await _repository.updateMeal(event.meal);
      add(LoadDailyNutrition(_currentDate));
    } catch (e) {
      emit(NutritionError(e.toString()));
    }
  }

  NutritionLoaded _buildLoadedState(List<MealEntry> meals, DateTime date) {
    final consumed = meals.where((m) => m.isConsumed).toList();
    double totalCal = 0, totalPro = 0, totalCarb = 0, totalFib = 0;
    for (final m in consumed) {
      totalCal += m.calories;
      totalPro += m.protein;
      totalCarb += m.carbs;
      totalFib += m.fiber;
    }
    return NutritionLoaded(
      meals: meals,
      totalCalories: totalCal,
      totalProtein: totalPro,
      totalCarbs: totalCarb,
      totalFiber: totalFib,
      date: date,
    );
  }
}
