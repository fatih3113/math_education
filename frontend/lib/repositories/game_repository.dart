import '../../models/game_session_model.dart';
import '../../models/question_model.dart';
import '../../models/statistics_model.dart';
import '../../services/api_service.dart';
import '../../services/storage/storage_service.dart';
import 'package:uuid/uuid.dart';

class GameRepository {
  final ApiService _apiService;
  final StorageService _storageService;
  final _uuid = const Uuid();

  GameRepository({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<GameSessionModel> startSession({
    required String userId,
    required int level,
    required String operation,
    required String difficulty,
  }) async {
    try {
      final response = await _apiService.post('/game/sessions', {
        'userId': userId,
        'level': level,
        'operation': operation,
        'difficulty': difficulty,
      }) as Map<String, dynamic>;
      return GameSessionModel.fromJson(response);
    } catch (_) {
      // Offline mode: create local session
      return GameSessionModel(
        id: _uuid.v4(),
        userId: userId,
        level: level,
        operation: operation,
        difficulty: difficulty,
        startedAt: DateTime.now(),
      );
    }
  }

  Future<GameSessionModel?> finishSession({
    required String sessionId,
    required int score,
    required int correct,
    required int wrong,
    required int hintsUsed,
    required int bestCombo,
    required int totalTimeSeconds,
  }) async {
    try {
      final response =
          await _apiService.put('/game/sessions/$sessionId/finish', {
        'score': score,
        'correct': correct,
        'wrong': wrong,
        'hintsUsed': hintsUsed,
        'bestCombo': bestCombo,
        'totalTimeSeconds': totalTimeSeconds,
      }) as Map<String, dynamic>;
      return GameSessionModel.fromJson(response);
    } catch (_) {
      return null;
    }
  }

  Future<void> submitAnswer({
    required String userId,
    required String sessionId,
    required QuestionModel question,
    required int userAnswer,
    required bool isCorrect,
    required int attempt,
    required bool usedHint,
    required int responseTimeMs,
  }) async {
    try {
      await _apiService.post('/game/answers', {
        'userId': userId,
        'sessionId': sessionId,
        'questionId': question.id,
        'operation': question.operation.name,
        'operand1': question.operand1,
        'operand2': question.operand2,
        'correctAnswer': question.correctAnswer,
        'userAnswer': userAnswer,
        'isCorrect': isCorrect,
        'attempt': attempt,
        'usedHint': usedHint,
        'responseTimeMs': responseTimeMs,
      });
    } catch (_) {
      // Store offline for later sync
      _saveOfflineAnswer(userId, question, userAnswer, isCorrect);
    }
  }

  /// Update statistics directly via the statistics endpoint.
  /// Useful for updating stats without a full game session (e.g. offline sync).
  Future<void> updateStatistics({
    required String userId,
    required String operation,
    required bool isCorrect,
    required int score,
  }) async {
    try {
      await _apiService.post('/statistics/$userId/update', {
        'operation': operation,
        'isCorrect': isCorrect,
        'score': score,
      });
    } catch (_) {
      // Silently fail - offline mode
    }
  }

  /// Record a completed session directly into statistics.
  /// Called as a fallback if finishSession() did not trigger stats update.
  Future<void> recordSessionStats({
    required String userId,
    required String operation,
    required int correct,
    required int wrong,
    required int score,
    required int bestCombo,
    int hintsUsed = 0,
  }) async {
    try {
      await _apiService.post('/statistics/$userId/session', {
        'operation': operation,
        'correct': correct,
        'wrong': wrong,
        'score': score,
        'bestCombo': bestCombo,
        'hintsUsed': hintsUsed,
      });
    } catch (_) {
      // Silently fail - offline mode
    }
  }

  void _saveOfflineAnswer(
    String userId,
    QuestionModel question,
    int userAnswer,
    bool isCorrect,
  ) {
    // Save to local stats for offline mode
    final stats = _storageService.getOfflineStats() ??
        {
          'totalQuestions': 0,
          'totalCorrect': 0,
        };
    stats['totalQuestions'] = (stats['totalQuestions'] as int) + 1;
    if (isCorrect) {
      stats['totalCorrect'] = (stats['totalCorrect'] as int) + 1;
    }
    _storageService.saveOfflineStats(stats);
  }

  Future<StatisticsModel?> getUserStatistics(String userId) async {
    try {
      final response =
          await _apiService.get('/statistics/$userId') as Map<String, dynamic>;
      return StatisticsModel.fromJson(response);
    } catch (_) {
      return null;
    }
  }

  Future<List<GameSessionModel>> getRecentSessions(String userId) async {
    try {
      final response = await _apiService.get(
        '/game/sessions?userId=$userId&limit=10',
      ) as List<dynamic>;
      return response
          .map((s) => GameSessionModel.fromJson(s as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
