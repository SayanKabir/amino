import 'package:amino/data/models/user_preferences_model.dart';
import 'package:amino/data/services/hive_service.dart';
import 'package:amino/domain/entities/user_preferences.dart';
import 'package:amino/domain/repositories/user_preferences_repository.dart';

class UserPreferencesRepositoryImpl implements UserPreferencesRepository {
  final HiveService _hiveService;

  UserPreferencesRepositoryImpl({required HiveService hiveService})
      : _hiveService = hiveService;

  @override
  Future<UserPreferences> getPreferences() async {
    final model = _hiveService.userPreferences.get('prefs');
    if (model != null) {
      return model.toEntity();
    }
    return const UserPreferences();
  }

  @override
  Future<void> savePreferences(UserPreferences preferences) async {
    final model = UserPreferencesModel.fromEntity(preferences);
    await _hiveService.userPreferences.put('prefs', model);
  }
}
