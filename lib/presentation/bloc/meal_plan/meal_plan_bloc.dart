import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amino/domain/repositories/meal_plan_repository.dart';
import 'package:amino/presentation/bloc/meal_plan/meal_plan_event.dart';
import 'package:amino/presentation/bloc/meal_plan/meal_plan_state.dart';

class MealPlanBloc extends Bloc<MealPlanEvent, MealPlanState> {
  final MealPlanRepository _repository;
  DateTime _selectedDate = DateTime.now();

  MealPlanBloc({required MealPlanRepository repository})
      : _repository = repository,
        super(MealPlanInitial()) {
    on<LoadMealPlan>(_onLoad);
    on<AddPlannedMeal>(_onAdd);
    on<TogglePlannedMealConsumed>(_onToggle);
    on<RemovePlannedMeal>(_onRemove);
  }

  Future<void> _onLoad(
    LoadMealPlan event,
    Emitter<MealPlanState> emit,
  ) async {
    emit(MealPlanLoading());
    try {
      _selectedDate = event.date;
      final weekPlan = await _repository.getWeekPlan(event.date);
      emit(MealPlanLoaded(
        weekPlan: weekPlan,
        selectedDate: event.date,
      ));
    } catch (e) {
      emit(MealPlanError(e.toString()));
    }
  }

  Future<void> _onAdd(
    AddPlannedMeal event,
    Emitter<MealPlanState> emit,
  ) async {
    try {
      await _repository.addPlannedMeal(event.meal);
      add(LoadMealPlan(_selectedDate));
    } catch (e) {
      emit(MealPlanError(e.toString()));
    }
  }

  Future<void> _onToggle(
    TogglePlannedMealConsumed event,
    Emitter<MealPlanState> emit,
  ) async {
    try {
      await _repository.toggleConsumed(event.mealId);
      add(LoadMealPlan(_selectedDate));
    } catch (e) {
      emit(MealPlanError(e.toString()));
    }
  }

  Future<void> _onRemove(
    RemovePlannedMeal event,
    Emitter<MealPlanState> emit,
  ) async {
    try {
      await _repository.removePlannedMeal(event.mealId);
      add(LoadMealPlan(_selectedDate));
    } catch (e) {
      emit(MealPlanError(e.toString()));
    }
  }
}
