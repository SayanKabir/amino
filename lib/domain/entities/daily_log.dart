import 'package:equatable/equatable.dart';

class DailyLog extends Equatable {
  final DateTime date;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFiber;
  final int waterIntakeMl;

  const DailyLog({
    required this.date,
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalCarbs = 0,
    this.totalFiber = 0,
    this.waterIntakeMl = 0,
  });

  DailyLog copyWith({
    DateTime? date,
    double? totalCalories,
    double? totalProtein,
    double? totalCarbs,
    double? totalFiber,
    int? waterIntakeMl,
  }) {
    return DailyLog(
      date: date ?? this.date,
      totalCalories: totalCalories ?? this.totalCalories,
      totalProtein: totalProtein ?? this.totalProtein,
      totalCarbs: totalCarbs ?? this.totalCarbs,
      totalFiber: totalFiber ?? this.totalFiber,
      waterIntakeMl: waterIntakeMl ?? this.waterIntakeMl,
    );
  }

  @override
  List<Object?> get props => [
        date,
        totalCalories,
        totalProtein,
        totalCarbs,
        totalFiber,
        waterIntakeMl,
      ];
}
