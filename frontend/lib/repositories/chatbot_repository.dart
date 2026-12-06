import '../../models/chat_model.dart';
import '../../models/question_model.dart';
import '../../services/api_service.dart';
import '../../core/errors/app_exceptions.dart';
import 'package:uuid/uuid.dart';

class ChatbotRepository {
  final ApiService _apiService;
  final _uuid = const Uuid();
  String? _currentConversationId;

  ChatbotRepository({required ApiService apiService})
      : _apiService = apiService;

  String get currentConversationId {
    _currentConversationId ??= _uuid.v4();
    return _currentConversationId!;
  }

  void startNewConversation() {
    _currentConversationId = _uuid.v4();
  }

  Future<ChatMessageModel> sendMessage({
    required String userId,
    required String message,
    required QuestionModel question,
    int? userAnswer,
    int attempt = 1,
    int hintCount = 0,
  }) async {
    try {
      final response = await _apiService.post('/chatbot/message', {
        'message': message,
        'userId': userId,
        'conversationId': currentConversationId,
        'question': question.displayQuestion,
        'operation': question.operation.name,
        'operand1': question.operand1,
        'operand2': question.operand2,
        'correctAnswer': question.correctAnswer,
        'userAnswer': userAnswer,
        'level': question.level,
        'difficulty': question.difficulty.name,
        'attempt': attempt,
        'hintCount': hintCount,
      }) as Map<String, dynamic>;

      return ChatMessageModel(
        id: _uuid.v4(),
        conversationId: currentConversationId,
        role: ChatRole.assistant,
        message: response['message'] as String,
        createdAt: DateTime.now(),
      );
    } on NetworkException {
      return ChatMessageModel(
        id: _uuid.v4(),
        conversationId: currentConversationId,
        role: ChatRole.assistant,
        message:
            'Maaf, Math Buddy sedang tidak tersedia. Periksa koneksi internet kamu ya! 📡\n\nCoba kerjakan soal ini sendiri dulu. Kamu pasti bisa! 💪',
        createdAt: DateTime.now(),
      );
    } catch (_) {
      return ChatMessageModel(
        id: _uuid.v4(),
        conversationId: currentConversationId,
        role: ChatRole.assistant,
        message:
            'Maaf, terjadi kesalahan. Math Buddy sedang istirahat sebentar 😅\nCoba lagi nanti ya!',
        createdAt: DateTime.now(),
      );
    }
  }

  Future<List<ChatMessageModel>> getConversationHistory(
    String conversationId,
  ) async {
    try {
      final response = await _apiService
          .get('/chatbot/conversations/$conversationId') as List<dynamic>;
      return response
          .map((m) => ChatMessageModel.fromJson(m as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
