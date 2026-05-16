import 'package:hive_ce/hive.dart';
import 'package:amino/domain/entities/user_preferences.dart';

class UserPreferencesModel extends HiveObject {
  late double dailyCalorieGoal;
  late double proteinGoal;
  late double carbsGoal;
  late double fiberGoal;
  late int waterGoalMl;
  late bool notificationsEnabled;
  late int waterReminderIntervalMinutes;

  UserPreferencesModel({
    this.dailyCalorieGoal = 2000,
    this.proteinGoal = 150,
    this.carbsGoal = 250,
    this.fiberGoal = 30,
    this.waterGoalMl = 3000,
    this.notificationsEnabled = true,
    this.waterReminderIntervalMinutes = 60,
  });

  UserPreferences toEntity() {
    return UserPreferences(
      dailyCalorieGoal: dailyCalorieGoal,
      proteinGoal: proteinGoal,
      carbsGoal: carbsGoal,
      fiberGoal: fiberGoal,
      waterGoalMl: waterGoalMl,
      notificationsEnabled: notificationsEnabled,
      waterReminderIntervalMinutes: waterReminderIntervalMinutes,
    );
  }

  factory UserPreferencesModel.fromEntity(UserPreferences entity) {
    return UserPreferencesModel(
      dailyCalorieGoal: entity.dailyCalorieGoal,
      proteinGoal: entity.proteinGoal,
      carbsGoal: entity.carbsGoal,
      fiberGoal: entity.fiberGoal,
      waterGoalMl: entity.waterGoalMl,
      notificationsEnabled: entity.notificationsEnabled,
      waterReminderIntervalMinutes: entity.waterReminderIntervalMinutes,
    );
  }
}

class UserPreferencesModelAdapter extends TypeAdapter<UserPreferencesModel> {
  @override
  final int typeId = 2;

  @override
  UserPreferencesModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return UserPreferencesModel(
      dailyCalorieGoal: (fields[0] as num).toDouble(),
      proteinGoal: (fields[1] as num).toDouble(),
      carbsGoal: (fields[2] as num).toDouble(),
      fiberGoal: (fields[3] as num).toDouble(),
      waterGoalMl: (fields[4] as num).toInt(),
      notificationsEnabled: fields[5] as bool,
      waterReminderIntervalMinutes: (fields[6] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, UserPreferencesModel obj) {
    writer.writeByte(7);
    writer.writeByte(0);
    writer.write(obj.dailyCalorieGoal);
    writer.writeByte(1);
    writer.write(obj.proteinGoal);
    writer.writeByte(2);
    writer.write(obj.carbsGoal);
    writer.writeByte(3);
    writer.write(obj.fiberGoal);
    writer.writeByte(4);
    writer.write(obj.waterGoalMl);
    writer.writeByte(5);
    writer.write(obj.notificationsEnabled);
    writer.writeByte(6);
    writer.write(obj.waterReminderIntervalMinutes);
  }
}
