
class AppConstants {
  static const String appName = 'Math Buddy';
  static const String appTagline = 'Belajar Matematika Jadi Seru!';

  // API Base URL — auto-detect by platform
  // Web              : http://localhost:3000
  // Android via USB  : http://localhost:3000  (pakai: adb reverse tcp:3000 tcp:3000)
  // Android Emulator : http://10.0.2.2:3000   (ubah jika pakai emulator)
  // Override via env : --dart-define=BASE_URL=http://...
  static String get baseUrl {
    const envUrl = String.fromEnvironment('BASE_URL', defaultValue: '');
    if (envUrl.isNotEmpty) return envUrl;
    // Web & USB physical device (dengan adb reverse tcp:3000 tcp:3000) → localhost
    // Emulator: ganti ke 'http://10.0.2.2:3000'
    return 'http://localhost:3000';
  }

  // API path prefix (must match backend app.setGlobalPrefix)
  static const String apiPrefix = '/api';

  // Game Settings
  static const int questionsPerSession = 10;
  static const int maxLives = 3;
  static const int pointsPerCorrect = 10;
  static const int comboThreshold2x = 2;
  static const int comboThreshold3x = 3;
  static const int comboThreshold5x = 5;

  // Hint System
  static const int maxHints = 3;

  // Difficulty Ranges
  static const Map<String, Map<String, List<int>>> difficultyRanges = {
    'addition': {
      'easy': [1, 10],
      'medium': [10, 50],
      'hard': [50, 200],
    },
    'subtraction': {
      'easy': [1, 10],
      'medium': [10, 50],
      'hard': [50, 200],
    },
    'multiplication': {
      'easy': [1, 5],
      'medium': [5, 10],
      'hard': [10, 20],
    },
    'division': {
      'easy': [1, 5],
      'medium': [5, 10],
      'hard': [10, 20],
    },
  };

  // Storage Keys
  static const String keyToken = 'auth_token';
  static const String keyUser = 'current_user';
  static const String keyScore = 'total_score';
  static const String keyStreak = 'current_streak';
  static const String keyOfflineStats = 'offline_stats';
}
