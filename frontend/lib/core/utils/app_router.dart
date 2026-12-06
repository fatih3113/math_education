import 'package:go_router/go_router.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/level/screens/level_screen.dart';
import '../../features/level/screens/operation_select_screen.dart';
import '../../features/game/screens/game_screen.dart';
import '../../features/game/screens/game_result_screen.dart';
import '../../features/statistics/screens/statistics_screen.dart';
import '../../features/achievement/screens/achievement_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/chatbot/screens/chatbot_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String level = '/level';
  static const String operationSelect = '/operation-select';
  static const String game = '/game';
  static const String gameResult = '/game-result';
  static const String statistics = '/statistics';
  static const String achievement = '/achievement';
  static const String profile = '/profile';
  static const String chatbot = '/chatbot';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(
        path: splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: level,
        builder: (context, state) => const LevelScreen(),
      ),
      GoRoute(
        path: operationSelect,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return OperationSelectScreen(
            levelId: extra?['levelId'] as int? ?? 1,
          );
        },
      ),
      GoRoute(
        path: game,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return GameScreen(
            operation: extra?['operation'] as String? ?? 'addition',
            difficulty: extra?['difficulty'] as String? ?? 'easy',
            levelId: extra?['levelId'] as int? ?? 1,
          );
        },
      ),
      GoRoute(
        path: gameResult,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return GameResultScreen(
            score: extra?['score'] as int? ?? 0,
            correct: extra?['correct'] as int? ?? 0,
            wrong: extra?['wrong'] as int? ?? 0,
            totalTime: extra?['totalTime'] as int? ?? 0,
            hintsUsed: extra?['hintsUsed'] as int? ?? 0,
            bestCombo: extra?['bestCombo'] as int? ?? 0,
            operation: extra?['operation'] as String? ?? 'addition',
            difficulty: extra?['difficulty'] as String? ?? 'easy',
            levelId: extra?['levelId'] as int? ?? 1,
          );
        },
      ),
      GoRoute(
        path: statistics,
        builder: (context, state) => const StatisticsScreen(),
      ),
      GoRoute(
        path: achievement,
        builder: (context, state) => const AchievementScreen(),
      ),
      GoRoute(
        path: profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: chatbot,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ChatbotScreen(
            questionContext: extra?['questionContext'] as Map<String, dynamic>?,
          );
        },
      ),
    ],
  );
}
