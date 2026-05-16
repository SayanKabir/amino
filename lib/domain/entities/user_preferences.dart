import 'package:equatable/equatable.dart';

class UserPreferences extends Equatable {
  final double dailyCalorieGoal;
  final double proteinGoal;
  final double carbsGoal;
  final double fiberGoal;
  final int waterGoalMl;
  final bool notificationsEnabled;
  final int waterReminderIntervalMinutes;

  const UserPreferences({
    this.dailyCalorieGoal = 2000,
    this.proteinGoal = 150,
    this.carbsGoal = 250,
    this.fiberGoal = 30,
    this.waterGoalMl = 3000,
    this.notificationsEnabled = true,
    this.waterReminderIntervalMinutes = 60,
  });

  UserPreferences copyWith({
    double? dailyCalorieGoal,
    double? proteinGoal,
    double? carbsGoal,
    double? fiberGoal,
    int? waterGoalMl,
    bool? notificationsEnabled,
    int? waterReminderIntervalMinutes,
  }) {
    return UserPreferences(
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      proteinGoal: proteinGoal ?? this.proteinGoal,
      carbsGoal: carbsGoal ?? this.carbsGoal,
      fiberGoal: fiberGoal ?? this.fiberGoal,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      waterReminderIntervalMinutes:
          waterReminderIntervalMinutes ?? this.waterReminderIntervalMinutes,
    );
  }

  @override
  List<Object?> get props => [
        dailyCalorieGoal,
        proteinGoal,
        carbsGoal,
        fiberGoal,
        waterGoalMl,
        notificationsEnabled,
        waterReminderIntervalMinutes,
      ];
}
