import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/storage/storage_service.dart';

class AuthRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  AuthRepository({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post('/auth/login', {
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;

    final token = response['access_token'] as String;
    final user = UserModel.fromJson(response['user'] as Map<String, dynamic>);

    await _storageService.saveToken(token);
    await _storageService.saveUser(user);

    return user;
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;

    final token = response['access_token'] as String;
    final user = UserModel.fromJson(response['user'] as Map<String, dynamic>);

    await _storageService.saveToken(token);
    await _storageService.saveUser(user);

    return user;
  }

  Future<void> logout() async {
    await _storageService.clearAll();
  }

  Future<UserModel?> getCurrentUser() async {
    return _storageService.getUser();
  }

  Future<bool> isLoggedIn() async {
    final token = await _storageService.getToken();
    return token != null;
  }

  Future<void> forgotPassword(String email) async {
    await _apiService.post('/auth/forgot-password', {'email': email});
  }

  /// Fetch the latest user data from backend and save locally.
  Future<UserModel?> refreshUser(String userId) async {
    try {
      final response =
          await _apiService.get('/users/$userId') as Map<String, dynamic>;
      final user = UserModel.fromJson(response);
      await _storageService.saveUser(user);
      return user;
    } catch (_) {
      return null;
    }
  }

  /// Update user game stats on the backend (score, level, streak, etc.).
  Future<void> syncUserStats({
    required String userId,
    required int totalScore,
    required int totalCorrect,
    required int totalQuestions,
    required int currentLevel,
    required int streak,
  }) async {
    try {
      final response = await _apiService.put('/users/$userId/stats', {
        'totalScore': totalScore,
        'totalCorrect': totalCorrect,
        'totalQuestions': totalQuestions,
        'currentLevel': currentLevel,
        'streak': streak,
      }) as Map<String, dynamic>;
      final updatedUser = UserModel.fromJson(response);
      await _storageService.saveUser(updatedUser);
    } catch (_) {
      // Silently fail - will sync next time
    }
  }
}
