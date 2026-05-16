import 'package:equatable/equatable.dart';

class MealEntry extends Equatable {
  final String id;
  final DateTime timestamp;
  final String? imagePath;
  final String? rawText;
  final double calories;
  final double protein;
  final double carbs;
  final double fiber;
  final List<String> foodItems;
  final bool isPlanned;
  final bool isConsumed;
  final String? mealType;
  final String? notes;

  const MealEntry({
    required this.id,
    required this.timestamp,
    this.imagePath,
    this.rawText,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fiber,
    this.foodItems = const [],
    this.isPlanned = false,
    this.isConsumed = false,
    this.mealType,
    this.notes,
  });

  MealEntry copyWith({
    String? id,
    DateTime? timestamp,
    String? imagePath,
    String? rawText,
    double? calories,
    double? protein,
    double? carbs,
    double? fiber,
    List<String>? foodItems,
    bool? isPlanned,
    bool? isConsumed,
    String? mealType,
    String? notes,
  }) {
    return MealEntry(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      imagePath: imagePath ?? this.imagePath,
      rawText: rawText ?? this.rawText,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fiber: fiber ?? this.fiber,
      foodItems: foodItems ?? this.foodItems,
      isPlanned: isPlanned ?? this.isPlanned,
      isConsumed: isConsumed ?? this.isConsumed,
      mealType: mealType ?? this.mealType,
      notes: notes ?? this.notes,
    );
  }

  String get displayName {
    if (foodItems.isNotEmpty) {
      return foodItems.join(', ');
    }
    if (rawText != null && rawText!.isNotEmpty) {
      return rawText!;
    }
    return 'Meal';
  }

  @override
  List<Object?> get props => [
        id,
        timestamp,
        imagePath,
        rawText,
        calories,
        protein,
        carbs,
        fiber,
        foodItems,
        isPlanned,
        isConsumed,
        mealType,
        notes,
      ];
}
