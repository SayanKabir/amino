import 'package:amino/domain/entities/daily_log.dart';

abstract class HydrationRepository {
  Future<DailyLog> getDailyLog(DateTime date);
  Future<void> addWater(DateTime date, int ml);
  Future<void> resetWater(DateTime date);
  Future<void> updateWaterGoal(int goalMl);
  Future<int> getWaterGoal();
}
