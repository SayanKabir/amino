import 'package:hive_ce/hive.dart';
import 'package:amino/domain/entities/nutritional_data.dart';

class NutritionalDataModel {
  final double calories;
  final double protein;
  final double carbs;
  final double fiber;
  final List<String> foodItems;

  const NutritionalDataModel({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fiber,
    this.foodItems = const [],
  });

  NutritionalData toEntity() {
    return NutritionalData(
      calories: calories,
      protein: protein,
      carbs: carbs,
      fiber: fiber,
      foodItems: List<String>.from(foodItems),
    );
  }

  factory NutritionalDataModel.fromEntity(NutritionalData entity) {
    return NutritionalDataModel(
      calories: entity.calories,
      protein: entity.protein,
      carbs: entity.carbs,
      fiber: entity.fiber,
      foodItems: List<String>.from(entity.foodItems),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fiber': fiber,
      'foodItems': foodItems,
    };
  }

  factory NutritionalDataModel.fromMap(Map<dynamic, dynamic> map) {
    return NutritionalDataModel(
      calories: (map['calories'] as num).toDouble(),
      protein: (map['protein'] as num).toDouble(),
      carbs: (map['carbs'] as num).toDouble(),
      fiber: (map['fiber'] as num).toDouble(),
      foodItems: (map['foodItems'] as List?)?.cast<String>() ?? [],
    );
  }
}

class NutritionalDataModelAdapter extends TypeAdapter<NutritionalDataModel> {
  @override
  final int typeId = 3;

  @override
  NutritionalDataModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return NutritionalDataModel(
      calories: (fields[0] as num).toDouble(),
      protein: (fields[1] as num).toDouble(),
      carbs: (fields[2] as num).toDouble(),
      fiber: (fields[3] as num).toDouble(),
      foodItems: (fields[4] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, NutritionalDataModel obj) {
    writer.writeByte(5);
    writer.writeByte(0);
    writer.write(obj.calories);
    writer.writeByte(1);
    writer.write(obj.protein);
    writer.writeByte(2);
    writer.write(obj.carbs);
    writer.writeByte(3);
    writer.write(obj.fiber);
    writer.writeByte(4);
    writer.write(obj.foodItems);
  }
}
