import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences _prefs;

  const AuthLocalDataSourceImpl(this._prefs);

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      await _prefs.setString(AppConstants.userKey, jsonEncode(user.toJson()));
    } catch (e) {
      throw CacheException('Failed to cache user: $e');
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final jsonStr = _prefs.getString(AppConstants.userKey);
      if (jsonStr == null) return null;
      return UserModel.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
    } catch (e) {
      throw CacheException('Failed to retrieve cached user: $e');
    }
  }

  @override
  Future<void> clearUser() async {
    try {
      await _prefs.remove(AppConstants.userKey);
      await _prefs.remove(AppConstants.authTokenKey);
    } catch (e) {
      throw CacheException('Failed to clear user: $e');
    }
  }
}
