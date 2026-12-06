import '../../models/achievement_model.dart';
import '../../services/api_service.dart';
import '../../services/storage/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AchievementRepository {
  final ApiService _apiService;
  // ignore: unused_field
  final StorageService _storageService;

  AchievementRepository({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<List<AchievementModel>> getUserAchievements(String userId) async {
    try {
      final response = await _apiService
          .get('/achievements/user/$userId') as List<dynamic>;
      return response
          .map((a) => AchievementModel.fromJson(a as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Return default achievements in offline mode
      return DefaultAchievements.all;
    }
  }

  Future<AchievementModel?> unlockAchievement({
    required String userId,
    required String achievementId,
  }) async {
    try {
      final response = await _apiService.post('/achievements/unlock', {
        'userId': userId,
        'achievementId': achievementId,
      }) as Map<String, dynamic>;
      return AchievementModel.fromJson(response);
    } catch (_) {
      // Save locally
      await _saveLocalUnlock(achievementId);
      return DefaultAchievements.all
          .where((a) => a.id == achievementId)
          .firstOrNull
          ?.copyWith(isUnlocked: true, unlockedAt: DateTime.now());
    }
  }

  Future<List<String>> checkAndUnlock({
    required String userId,
    required int totalScore,
    required int totalCorrect,
    required int streak,
    required Map<String, int> operationCounts,
  }) async {
    final unlocked = <String>[];
    
    if (totalCorrect >= 1 && !await _isUnlocked('first_answer')) {
      unlocked.add('first_answer');
    }
    if (totalScore >= 100 && !await _isUnlocked('points_100')) {
      unlocked.add('points_100');
    }
    if (totalScore >= 500 && !await _isUnlocked('points_500')) {
      unlocked.add('points_500');
    }
    if (streak >= 5 && !await _isUnlocked('streak_5')) {
      unlocked.add('streak_5');
    }
    if (streak >= 10 && !await _isUnlocked('streak_10')) {
      unlocked.add('streak_10');
    }
    if ((operationCounts['addition'] ?? 0) >= 20 && !await _isUnlocked('addition_master')) {
      unlocked.add('addition_master');
    }
    if ((operationCounts['subtraction'] ?? 0) >= 20 && !await _isUnlocked('subtraction_master')) {
      unlocked.add('subtraction_master');
    }
    if ((operationCounts['multiplication'] ?? 0) >= 20 && !await _isUnlocked('multiplication_master')) {
      unlocked.add('multiplication_master');
    }
    if ((operationCounts['division'] ?? 0) >= 20 && !await _isUnlocked('division_master')) {
      unlocked.add('division_master');
    }

    for (final id in unlocked) {
      await unlockAchievement(userId: userId, achievementId: id);
    }
    return unlocked;
  }

  Future<bool> _isUnlocked(String achievementId) async {
    final prefs = await SharedPreferences.getInstance();
    final locallySaved = prefs.getStringList('unlocked_achievements') ?? [];
    return locallySaved.contains(achievementId);
  }

  Future<void> _saveLocalUnlock(String achievementId) async {
    final prefs = await SharedPreferences.getInstance();
    final locallySaved = prefs.getStringList('unlocked_achievements') ?? [];
    if (!locallySaved.contains(achievementId)) {
      locallySaved.add(achievementId);
      await prefs.setStringList('unlocked_achievements', locallySaved);
    }
  }
}
