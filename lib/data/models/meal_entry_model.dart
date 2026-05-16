import 'package:hive_ce/hive.dart';
import 'package:amino/domain/entities/meal_entry.dart';

class MealEntryModel extends HiveObject {
  late String id;
  late DateTime timestamp;
  late String? imagePath;
  late String? rawText;
  late double calories;
  late double protein;
  late double carbs;
  late double fiber;
  late List<String> foodItems;
  late bool isPlanned;
  late bool isConsumed;
  late String? mealType;
  late String? notes;

  MealEntryModel({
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

  MealEntry toEntity() {
    return MealEntry(
      id: id,
      timestamp: timestamp,
      imagePath: imagePath,
      rawText: rawText,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fiber: fiber,
      foodItems: List<String>.from(foodItems),
      isPlanned: isPlanned,
      isConsumed: isConsumed,
      mealType: mealType,
      notes: notes,
    );
  }

  factory MealEntryModel.fromEntity(MealEntry entity) {
    return MealEntryModel(
      id: entity.id,
      timestamp: entity.timestamp,
      imagePath: entity.imagePath,
      rawText: entity.rawText,
      calories: entity.calories,
      protein: entity.protein,
      carbs: entity.carbs,
      fiber: entity.fiber,
      foodItems: List<String>.from(entity.foodItems),
      isPlanned: entity.isPlanned,
      isConsumed: entity.isConsumed,
      mealType: entity.mealType,
      notes: entity.notes,
    );
  }
}

class MealEntryModelAdapter extends TypeAdapter<MealEntryModel> {
  @override
  final int typeId = 1;

  @override
  MealEntryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return MealEntryModel(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      imagePath: fields[2] as String?,
      rawText: fields[3] as String?,
      calories: (fields[4] as num).toDouble(),
      protein: (fields[5] as num).toDouble(),
      carbs: (fields[6] as num).toDouble(),
      fiber: (fields[7] as num).toDouble(),
      foodItems: (fields[8] as List).cast<String>(),
      isPlanned: fields[9] as bool,
      isConsumed: fields[10] as bool,
      mealType: numOfFields > 11 ? fields[11] as String? : null,
      notes: numOfFields > 12 ? fields[12] as String? : null,
    );
  }

  @override
  void write(BinaryWriter writer, MealEntryModel obj) {
    writer.writeByte(13);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.timestamp);
    writer.writeByte(2);
    writer.write(obj.imagePath);
    writer.writeByte(3);
    writer.write(obj.rawText);
    writer.writeByte(4);
    writer.write(obj.calories);
    writer.writeByte(5);
    writer.write(obj.protein);
    writer.writeByte(6);
    writer.write(obj.carbs);
    writer.writeByte(7);
    writer.write(obj.fiber);
    writer.writeByte(8);
    writer.write(obj.foodItems);
    writer.writeByte(9);
    writer.write(obj.isPlanned);
    writer.writeByte(10);
    writer.write(obj.isConsumed);
    writer.writeByte(11);
    writer.write(obj.mealType);
    writer.writeByte(12);
    writer.write(obj.notes);
  }
}
