import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:amino/data/models/daily_log_model.dart';
import 'package:amino/data/models/meal_entry_model.dart';
import 'package:amino/data/models/user_preferences_model.dart';
import 'package:amino/data/models/nutritional_data_model.dart';

class HiveService {
  static const String _dailyLogsBox = 'daily_logs';
  static const String _mealEntriesBox = 'meal_entries';
  static const String _userPreferencesBox = 'user_preferences';
  static const String _nlpCacheBox = 'nlp_cache';

  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();

    Hive.registerAdapter(DailyLogModelAdapter());
    Hive.registerAdapter(MealEntryModelAdapter());
    Hive.registerAdapter(UserPreferencesModelAdapter());
    Hive.registerAdapter(NutritionalDataModelAdapter());

    await Hive.openBox<DailyLogModel>(_dailyLogsBox);
    await Hive.openBox<MealEntryModel>(_mealEntriesBox);
    await Hive.openBox<UserPreferencesModel>(_userPreferencesBox);
    await Hive.openBox<NutritionalDataModel>(_nlpCacheBox);

    _initialized = true;
  }

  Box<DailyLogModel> get dailyLogs => Hive.box<DailyLogModel>(_dailyLogsBox);
  Box<MealEntryModel> get mealEntries =>
      Hive.box<MealEntryModel>(_mealEntriesBox);
  Box<UserPreferencesModel> get userPreferences =>
      Hive.box<UserPreferencesModel>(_userPreferencesBox);
  Box<NutritionalDataModel> get nlpCache =>
      Hive.box<NutritionalDataModel>(_nlpCacheBox);

  Future<void> clearAll() async {
    await dailyLogs.clear();
    await mealEntries.clear();
    await nlpCache.clear();
  }

  Future<void> close() async {
    await Hive.close();
  }
}
