import 'package:equatable/equatable.dart';
import 'package:amino/domain/entities/meal_entry.dart';
import 'package:amino/domain/entities/nutritional_data.dart';

abstract class NutritionState extends Equatable {
  const NutritionState();
  @override
  List<Object?> get props => [];
}

class NutritionInitial extends NutritionState {}

class NutritionLoading extends NutritionState {}

class NutritionLoaded extends NutritionState {
  final List<MealEntry> meals;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFiber;
  final DateTime date;

  const NutritionLoaded({
    required this.meals,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFiber,
    required this.date,
  });

  @override
  List<Object?> get props => [meals, totalCalories, totalProtein, totalCarbs, totalFiber, date];
}

class NutritionScanInProgress extends NutritionState {}

class NutritionScanResult extends NutritionState {
  final NutritionalData data;
  final String? imagePath;
  final String? rawText;

  const NutritionScanResult({
    required this.data,
    this.imagePath,
    this.rawText,
  });

  @override
  List<Object?> get props => [data, imagePath, rawText];
}

class NutritionError extends NutritionState {
  final String message;
  const NutritionError(this.message);
  @override
  List<Object?> get props => [message];
}
