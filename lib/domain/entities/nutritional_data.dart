import 'package:equatable/equatable.dart';

class NutritionalData extends Equatable {
  final double calories;
  final double protein;
  final double carbs;
  final double fiber;
  final List<String> foodItems;

  const NutritionalData({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fiber,
    this.foodItems = const [],
  });

  const NutritionalData.empty()
      : calories = 0,
        protein = 0,
        carbs = 0,
        fiber = 0,
        foodItems = const [];

  NutritionalData copyWith({
    double? calories,
    double? protein,
    double? carbs,
    double? fiber,
    List<String>? foodItems,
  }) {
    return NutritionalData(
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fiber: fiber ?? this.fiber,
      foodItems: foodItems ?? this.foodItems,
    );
  }

  NutritionalData operator +(NutritionalData other) {
    return NutritionalData(
      calories: calories + other.calories,
      protein: protein + other.protein,
      carbs: carbs + other.carbs,
      fiber: fiber + other.fiber,
      foodItems: [...foodItems, ...other.foodItems],
    );
  }

  factory NutritionalData.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>?)
            ?.map((item) => item is Map ? (item['name'] as String?) ?? '' : item.toString())
            .where((name) => name.isNotEmpty)
            .toList() ??
        [];

    return NutritionalData(
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
      foodItems: items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fiber': fiber,
      'items': foodItems.map((name) => {'name': name}).toList(),
    };
  }

  @override
  List<Object?> get props => [calories, protein, carbs, fiber, foodItems];
}
