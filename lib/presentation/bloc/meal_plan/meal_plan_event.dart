import 'package:equatable/equatable.dart';
import 'package:amino/domain/entities/meal_entry.dart';

abstract class MealPlanEvent extends Equatable {
  const MealPlanEvent();
  @override
  List<Object?> get props => [];
}

class LoadMealPlan extends MealPlanEvent {
  final DateTime date;
  const LoadMealPlan(this.date);
  @override
  List<Object?> get props => [date];
}

class AddPlannedMeal extends MealPlanEvent {
  final MealEntry meal;
  const AddPlannedMeal(this.meal);
  @override
  List<Object?> get props => [meal];
}

class TogglePlannedMealConsumed extends MealPlanEvent {
  final String mealId;
  const TogglePlannedMealConsumed(this.mealId);
  @override
  List<Object?> get props => [mealId];
}

class RemovePlannedMeal extends MealPlanEvent {
  final String mealId;
  const RemovePlannedMeal(this.mealId);
  @override
  List<Object?> get props => [mealId];
}
