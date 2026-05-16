import 'package:amino/domain/entities/user_preferences.dart';

abstract class UserPreferencesRepository {
  Future<UserPreferences> getPreferences();
  Future<void> savePreferences(UserPreferences preferences);
}
