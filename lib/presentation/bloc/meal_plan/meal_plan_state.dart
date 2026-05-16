import 'package:equatable/equatable.dart';
import 'package:amino/domain/entities/meal_entry.dart';

abstract class MealPlanState extends Equatable {
  const MealPlanState();
  @override
  List<Object?> get props => [];
}

class MealPlanInitial extends MealPlanState {}

class MealPlanLoading extends MealPlanState {}

class MealPlanLoaded extends MealPlanState {
  final Map<DateTime, List<MealEntry>> weekPlan;
  final DateTime selectedDate;

  const MealPlanLoaded({
    required this.weekPlan,
    required this.selectedDate,
  });

  @override
  List<Object?> get props => [weekPlan, selectedDate];
}

class MealPlanError extends MealPlanState {
  final String message;
  const MealPlanError(this.message);
  @override
  List<Object?> get props => [message];
}
