import 'package:amino/core/utils/date_utils.dart';
import 'package:amino/data/models/daily_log_model.dart';
import 'package:amino/data/models/user_preferences_model.dart';
import 'package:amino/data/services/hive_service.dart';
import 'package:amino/domain/entities/daily_log.dart';
import 'package:amino/domain/repositories/hydration_repository.dart';

class HydrationRepositoryImpl implements HydrationRepository {
  final HiveService _hiveService;

  HydrationRepositoryImpl({required HiveService hiveService})
      : _hiveService = hiveService;

  @override
  Future<DailyLog> getDailyLog(DateTime date) async {
    final dateKey = AminoDateUtils.formatDateKey(date);
    final model = _hiveService.dailyLogs.get(dateKey);

    if (model != null) {
      return model.toEntity();
    }

    return DailyLog(date: AminoDateUtils.dateOnly(date));
  }

  @override
  Future<void> addWater(DateTime date, int ml) async {
    final dateKey = AminoDateUtils.formatDateKey(date);
    var model = _hiveService.dailyLogs.get(dateKey);

    if (model == null) {
      model = DailyLogModel(
        date: AminoDateUtils.dateOnly(date),
        waterIntakeMl: ml,
      );
    } else {
      model.waterIntakeMl += ml;
    }

    await _hiveService.dailyLogs.put(dateKey, model);
  }

  @override
  Future<void> resetWater(DateTime date) async {
    final dateKey = AminoDateUtils.formatDateKey(date);
    final model = _hiveService.dailyLogs.get(dateKey);

    if (model != null) {
      model.waterIntakeMl = 0;
      await _hiveService.dailyLogs.put(dateKey, model);
    }
  }

  @override
  Future<void> updateWaterGoal(int goalMl) async {
    var prefs = _hiveService.userPreferences.get('prefs');
    if (prefs == null) {
      prefs = UserPreferencesModel(waterGoalMl: goalMl);
    } else {
      prefs.waterGoalMl = goalMl;
    }
    await _hiveService.userPreferences.put('prefs', prefs);
  }

  @override
  Future<int> getWaterGoal() async {
    final prefs = _hiveService.userPreferences.get('prefs');
    return prefs?.waterGoalMl ?? 3000;
  }
}
