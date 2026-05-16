import 'package:hive_ce/hive.dart';
import 'package:amino/domain/entities/daily_log.dart';
import 'package:amino/core/utils/date_utils.dart';

class DailyLogModel extends HiveObject {
  late DateTime date;
  late double totalCalories;
  late double totalProtein;
  late double totalCarbs;
  late double totalFiber;
  late int waterIntakeMl;

  DailyLogModel({
    required this.date,
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalCarbs = 0,
    this.totalFiber = 0,
    this.waterIntakeMl = 0,
  });

  DailyLog toEntity() {
    return DailyLog(
      date: date,
      totalCalories: totalCalories,
      totalProtein: totalProtein,
      totalCarbs: totalCarbs,
      totalFiber: totalFiber,
      waterIntakeMl: waterIntakeMl,
    );
  }

  factory DailyLogModel.fromEntity(DailyLog entity) {
    return DailyLogModel(
      date: entity.date,
      totalCalories: entity.totalCalories,
      totalProtein: entity.totalProtein,
      totalCarbs: entity.totalCarbs,
      totalFiber: entity.totalFiber,
      waterIntakeMl: entity.waterIntakeMl,
    );
  }

  String get dateKey => AminoDateUtils.formatDateKey(date);
}

class DailyLogModelAdapter extends TypeAdapter<DailyLogModel> {
  @override
  final int typeId = 0;

  @override
  DailyLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return DailyLogModel(
      date: fields[0] as DateTime,
      totalCalories: (fields[1] as num).toDouble(),
      totalProtein: (fields[2] as num).toDouble(),
      totalCarbs: (fields[3] as num).toDouble(),
      totalFiber: (fields[4] as num).toDouble(),
      waterIntakeMl: (fields[5] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyLogModel obj) {
    writer.writeByte(6);
    writer.writeByte(0);
    writer.write(obj.date);
    writer.writeByte(1);
    writer.write(obj.totalCalories);
    writer.writeByte(2);
    writer.write(obj.totalProtein);
    writer.writeByte(3);
    writer.write(obj.totalCarbs);
    writer.writeByte(4);
    writer.write(obj.totalFiber);
    writer.writeByte(5);
    writer.write(obj.waterIntakeMl);
  }
}
