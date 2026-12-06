import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../models/user_model.dart';

class StorageService {
  late final SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (!_initialized) {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
    }
  }

  // Token Management
  Future<void> saveToken(String token) async {
    await _prefs.setString(AppConstants.keyToken, token);
  }

  Future<String?> getToken() async {
    return _prefs.getString(AppConstants.keyToken);
  }

  Future<void> removeToken() async {
    await _prefs.remove(AppConstants.keyToken);
  }

  // User Management
  Future<void> saveUser(UserModel user) async {
    await _prefs.setString(AppConstants.keyUser, jsonEncode(user.toJson()));
  }

  Future<UserModel?> getUser() async {
    final userJson = _prefs.getString(AppConstants.keyUser);
    if (userJson == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> removeUser() async {
    await _prefs.remove(AppConstants.keyUser);
  }

  // Score & Streak
  Future<void> saveScore(int score) async {
    await _prefs.setInt(AppConstants.keyScore, score);
  }

  int getScore() => _prefs.getInt(AppConstants.keyScore) ?? 0;

  Future<void> saveStreak(int streak) async {
    await _prefs.setInt(AppConstants.keyStreak, streak);
  }

  int getStreak() => _prefs.getInt(AppConstants.keyStreak) ?? 0;

  // Level unlock storage
  Future<void> saveUnlockedLevel(int level) async {
    final current = getMaxUnlockedLevel();
    if (level > current) {
      await _prefs.setInt('max_unlocked_level', level);
    }
  }

  int getMaxUnlockedLevel() => _prefs.getInt('max_unlocked_level') ?? 1;

  // Offline stats
  Future<void> saveOfflineStats(Map<String, dynamic> stats) async {
    await _prefs.setString(AppConstants.keyOfflineStats, jsonEncode(stats));
  }

  Map<String, dynamic>? getOfflineStats() {
    final json = _prefs.getString(AppConstants.keyOfflineStats);
    if (json == null) return null;
    return jsonDecode(json) as Map<String, dynamic>;
  }

  // Clear all data (logout)
  Future<void> clearAll() async {
    final unlockedLevel = getMaxUnlockedLevel();
    await _prefs.clear();
    // Preserve level unlock data
    await _prefs.setInt('max_unlocked_level', unlockedLevel);
  }
}
