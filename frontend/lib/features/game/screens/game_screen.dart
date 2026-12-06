import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:signature/signature.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/question_model.dart';
import '../../../models/user_model.dart';
import '../../../services/question_generator_service.dart';
import '../../../services/storage/storage_service.dart';
import '../../../repositories/game_repository.dart';
import '../../../repositories/achievement_repository.dart';
import '../../../repositories/auth_repository.dart';
import '../../../services/api_service.dart';
import '../../../features/handwriting/handwriting_service.dart';
import '../../../widgets/stat_card.dart';
import '../../chatbot/screens/chatbot_screen.dart';

class GameScreen extends StatefulWidget {
  final String operation;
  final String difficulty;
  final int levelId;

  const GameScreen({
    super.key,
    required this.operation,
    required this.difficulty,
    required this.levelId,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  // Controllers
  late final SignatureController _signatureController;
  late final AnimationController _feedbackController;
  late final AnimationController _scorePopController;
  late final TextEditingController _manualInputController;

  // Services
  late final QuestionGeneratorService _questionGenerator;
  late final HandwritingRecognitionService _handwritingService;
  late final GameRepository _gameRepo;
  late final StorageService _storage;
  late final AchievementRepository _achievementRepo;
  late final AuthRepository _authRepo;

  // Game State
  List<QuestionModel> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int _lives = AppConstants.maxLives;
  int _combo = 0;
  int _bestCombo = 0;
  int _correct = 0;
  int _wrong = 0;
  int _hintsUsed = 0;
  int _attempt = 0;
  bool _usedHintThisQuestion = false;
  bool _isProcessing = false;
  bool _showFeedback = false;
  bool _feedbackIsCorrect = false;
  String _feedbackMessage = '';
  String _recognizedNumber = '';
  bool _useManualInput = false;
  String? _sessionId;
  UserModel? _user;
  DateTime? _questionStartTime;
  DateTime? _gameStartTime;

  // Score pop animation
  int _lastScoreGain = 0;
  bool _showScorePop = false;

  @override
  void initState() {
    super.initState();
    _signatureController = SignatureController(
      penStrokeWidth: 8,
      penColor: AppColors.primary,
      exportBackgroundColor: Colors.white,
    );
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scorePopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _manualInputController = TextEditingController();
    _questionGenerator = QuestionGeneratorService();
    _handwritingService = HandwritingServiceFactory.create();
    _storage = StorageService();

    _initGame();
  }

  Future<void> _initGame() async {
    await _storage.init();
    _user = await _storage.getUser();

    final apiService = ApiService(storageService: _storage);
    _gameRepo = GameRepository(apiService: apiService, storageService: _storage);
    _achievementRepo = AchievementRepository(apiService: apiService, storageService: _storage);
    _authRepo = AuthRepository(apiService: apiService, storageService: _storage);

    final operation = MathOperationExtension.fromString(widget.operation);
    final difficulty = Difficulty.values.firstWhere(
      (d) => d.name == widget.difficulty,
      orElse: () => Difficulty.easy,
    );

    _questions = _questionGenerator.generateBatch(
      operation: operation,
      difficulty: difficulty,
      level: widget.levelId,
      count: AppConstants.questionsPerSession,
    );

    if (_user != null) {
      final session = await _gameRepo.startSession(
        userId: _user!.id,
        level: widget.levelId,
        operation: widget.operation,
        difficulty: widget.difficulty,
      );
      _sessionId = session.id;
    }

    _questionStartTime = DateTime.now();
    _gameStartTime = DateTime.now();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _signatureController.dispose();
    _feedbackController.dispose();
    _scorePopController.dispose();
    _manualInputController.dispose();
    super.dispose();
  }

  QuestionModel? get _currentQuestion =>
      _questions.isEmpty || _currentIndex >= _questions.length
          ? null
          : _questions[_currentIndex];

  Future<void> _submitAnswer() async {
    if (_isProcessing || _currentQuestion == null) return;

    setState(() => _isProcessing = true);

    try {
      int? userAnswer;

      if (_useManualInput) {
        // Use manual typed input
        userAnswer = int.tryParse(_manualInputController.text.trim());
        if (userAnswer == null) {
          _showError('Masukkan angka yang valid!');
          setState(() => _isProcessing = false);
          return;
        }
      } else {
        // Try handwriting recognition first
        if (_signatureController.isEmpty) {
          _showError('Tulis jawabanmu dulu ya! ✏️');
          setState(() => _isProcessing = false);
          return;
        }

        final imageBytes = await _getCanvasImageBytes();
        if (imageBytes == null) {
          _showError('Gagal mengambil gambar. Coba lagi.');
          setState(() => _isProcessing = false);
          return;
        }

        final result = await _handwritingService.recognizeAnswer(imageBytes);
        if (!result.success || result.recognizedNumber == null) {
          // Fall back to manual input mode
          setState(() {
            _useManualInput = true;
            _isProcessing = false;
          });
          _showInfo('Angkanya belum terbaca 😅\nCoba tulis lebih besar dan jelas, atau ketik angka jawabanmu di bawah ya!');
          return;
        }
        userAnswer = result.recognizedNumber!;
        setState(() => _recognizedNumber = result.recognizedText);
      }

      _attempt++;
      final isCorrect = _questionGenerator.validateAnswer(_currentQuestion!, userAnswer);
      final responseTimeMs = _questionStartTime != null
          ? DateTime.now().difference(_questionStartTime!).inMilliseconds
          : 0;

      // Submit to backend
      if (_user != null && _sessionId != null) {
        await _gameRepo.submitAnswer(
          userId: _user!.id,
          sessionId: _sessionId!,
          question: _currentQuestion!,
          userAnswer: userAnswer,
          isCorrect: isCorrect,
          attempt: _attempt,
          usedHint: _usedHintThisQuestion,
          responseTimeMs: responseTimeMs,
        );
      }

      if (isCorrect) {
        _handleCorrectAnswer();
      } else {
        _handleWrongAnswer();
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _handleCorrectAnswer() {
    _combo++;
    _correct++;
    if (_combo > _bestCombo) _bestCombo = _combo;

    final points = _questionGenerator.calculateScore(AppConstants.pointsPerCorrect, _combo);
    _score += points;
    _lastScoreGain = points;

    setState(() {
      _showFeedback = true;
      _feedbackIsCorrect = true;
      _feedbackMessage = _getCorrectMessage();
      _showScorePop = true;
    });

    _scorePopController.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showScorePop = false);
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) _nextQuestion();
    });
  }

  void _handleWrongAnswer() {
    _combo = 0;
    _wrong++;

    // Don't reduce lives on first attempt to be friendly to kids
    if (_attempt >= 2) {
      _lives = (_lives - 1).clamp(0, AppConstants.maxLives);
    }

    setState(() {
      _showFeedback = true;
      _feedbackIsCorrect = false;
      _feedbackMessage = _attempt <= 1
          ? 'Belum tepat 😊\nCoba lagi ya!'
          : 'Hampir benar! Coba sekali lagi 💪';
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() => _showFeedback = false);
      _signatureController.clear();
      _manualInputController.clear();
      setState(() => _recognizedNumber = '');

      if (_lives <= 0) {
        _endGame();
      }
    });
  }

  void _nextQuestion() {
    if (!mounted) return;
    setState(() {
      _showFeedback = false;
      _currentIndex++;
      _attempt = 0;
      _usedHintThisQuestion = false;
      _recognizedNumber = '';
      _useManualInput = false;
    });
    _signatureController.clear();
    _manualInputController.clear();
    _questionStartTime = DateTime.now();

    if (_currentIndex >= _questions.length) {
      _endGame();
    }
  }

  Future<void> _endGame() async {
    final totalTimeSeconds = _gameStartTime != null
        ? DateTime.now().difference(_gameStartTime!).inSeconds
        : 0;

    if (_user != null) {
      if (_sessionId != null) {
        // Finish the session (backend will also update stats via GameService)
        await _gameRepo.finishSession(
          sessionId: _sessionId!,
          score: _score,
          correct: _correct,
          wrong: _wrong,
          hintsUsed: _hintsUsed,
          bestCombo: _bestCombo,
          totalTimeSeconds: totalTimeSeconds,
        );
      } else {
        // No session (offline mode) - update stats directly
        await _gameRepo.recordSessionStats(
          userId: _user!.id,
          operation: widget.operation,
          correct: _correct,
          wrong: _wrong,
          score: _score,
          bestCombo: _bestCombo,
          hintsUsed: _hintsUsed,
        );
      }

      // Update level unlock
      await _storage.saveUnlockedLevel(widget.levelId + 1);

      // Check achievements
      await _achievementRepo.checkAndUnlock(
        userId: _user!.id,
        totalScore: (_user!.totalScore) + _score,
        totalCorrect: (_user!.totalCorrect) + _correct,
        streak: _bestCombo,
        operationCounts: {widget.operation: _correct},
      );

      // Sync updated user stats to backend
      await _authRepo.syncUserStats(
        userId: _user!.id,
        totalScore: (_user!.totalScore) + _score,
        totalCorrect: (_user!.totalCorrect) + _correct,
        totalQuestions: (_user!.totalQuestions) + _correct + _wrong,
        currentLevel: widget.levelId + 1,
        streak: _bestCombo,
      );

      // Refresh local user data from backend
      await _authRepo.refreshUser(_user!.id);
    }

    if (mounted) {
      context.pushReplacement(
        AppRouter.gameResult,
        extra: {
          'score': _score,
          'correct': _correct,
          'wrong': _wrong,
          'totalTime': totalTimeSeconds,
          'hintsUsed': _hintsUsed,
          'bestCombo': _bestCombo,
          'operation': widget.operation,
          'difficulty': widget.difficulty,
          'levelId': widget.levelId,
        },
      );
    }
  }

  Future<Uint8List?> _getCanvasImageBytes() async {
    try {
      final bytes = await _signatureController.toPngBytes();
      return bytes;
    } catch (_) {
      return null;
    }
  }

  void _clearCanvas() {
    _signatureController.clear();
    _manualInputController.clear();
    setState(() {
      _recognizedNumber = '';
      _useManualInput = false;
    });
  }

  void _openChatbot() {
    if (_currentQuestion == null) return;
    setState(() {
      _usedHintThisQuestion = true;
      _hintsUsed++;
    });
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: ChatbotScreen(
          questionContext: {
            'question': _currentQuestion!.displayQuestion,
            'operation': _currentQuestion!.operation.name,
            'operand1': _currentQuestion!.operand1,
            'operand2': _currentQuestion!.operand2,
            'correctAnswer': _currentQuestion!.correctAnswer,
            'userAnswer': int.tryParse(_manualInputController.text) ?? 0,
            'level': widget.levelId,
            'difficulty': widget.difficulty,
            'attempt': _attempt,
            'hintCount': _hintsUsed,
          },
          isBottomSheet: true,
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showInfo(String msg) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Tips ✏️'),
        content: Text(msg),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  String _getCorrectMessage() {
    if (_combo >= 5) return 'LUAR BIASA!! 🔥 x$_combo Combo!';
    if (_combo >= 3) return 'KEREN BANGET! ⚡ x$_combo Combo!';
    if (_combo >= 2) return 'BAGUS! 🎉 x$_combo Combo!';
    const messages = ['Benar! 🎉', 'Hebat! ⭐', 'Pintar! 🌟', 'Mantap! 💪', 'Sempurna! 💫'];
    return messages[_correct % messages.length];
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final q = _currentQuestion;
    if (q == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          // Game background
          Container(
            decoration: const BoxDecoration(gradient: AppColors.gameGradient),
          ),
          SafeArea(
            child: Column(
              children: [
                // Stats bar
                GameStatBar(
                  score: _score,
                  lives: _lives,
                  maxLives: AppConstants.maxLives,
                  level: widget.levelId,
                  currentQuestion: _currentIndex + 1,
                  totalQuestions: _questions.length,
                ),
                // Progress
                _buildProgressBar(),
                // Main game content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        _buildQuestionCard(q),
                        const SizedBox(height: 16),
                        _buildDrawingCanvas(),
                        const SizedBox(height: 12),
                        if (_recognizedNumber.isNotEmpty) _buildRecognizedNumber(),
                        _buildManualInputToggle(),
                        if (_useManualInput) _buildManualInput(),
                        const SizedBox(height: 16),
                        _buildActionButtons(),
                        const SizedBox(height: 12),
                        _buildHelpButton(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Feedback overlay
          if (_showFeedback) _buildFeedbackOverlay(),

          // Score pop animation
          if (_showScorePop) _buildScorePop(),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (_currentIndex + 1) / _questions.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Soal ${_currentIndex + 1} / ${_questions.length}',
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(QuestionModel q) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            q.operation.displayName,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            q.questionText,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w800,
              fontSize: 48,
              color: AppColors.textPrimary,
            ),
          ),
          if (_combo >= 2) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '🔥 $_combo Combo! ${_combo >= 5 ? "x5" : _combo >= 3 ? "x3" : "x2"} Poin!',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
  }

  Widget _buildDrawingCanvas() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Signature(
              controller: _signatureController,
              backgroundColor: Colors.white,
              width: double.infinity,
              height: 200,
            ),
            if (_signatureController.isEmpty)
              Center(
                child: Text(
                  'Tulis jawabanmu di sini ✏️',
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.5),
                    fontFamily: 'Nunito',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecognizedNumber() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_fix_high, color: AppColors.primary, size: 18),
          const SizedBox(width: 6),
          Text(
            'Terbaca: "$_recognizedNumber"',
            style: const TextStyle(
              color: AppColors.primary,
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualInputToggle() {
    return TextButton.icon(
      onPressed: () => setState(() {
        _useManualInput = !_useManualInput;
      }),
      icon: Icon(_useManualInput ? Icons.edit_off : Icons.keyboard_rounded, size: 18),
      label: Text(
        _useManualInput ? 'Tutup ketikan' : 'Ketik angka jawaban',
        style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 13),
      ),
      style: TextButton.styleFrom(foregroundColor: AppColors.primaryLight),
    );
  }

  Widget _buildManualInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: _manualInputController,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w700,
          fontSize: 24,
          color: AppColors.textPrimary,
        ),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: 'Ketik jawabanmu di sini...',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        // Clear button
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _clearCanvas,
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Hapus', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Submit button
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _isProcessing ? null : _submitAnswer,
            icon: _isProcessing
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_rounded),
            label: Text(
              _isProcessing ? 'Mengecek...' : 'Jawab ✓',
              style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              shadowColor: AppColors.success.withValues(alpha: 0.4),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHelpButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _openChatbot,
        icon: const Text('💡', style: TextStyle(fontSize: 20)),
        label: const Text(
          'Butuh Bantuan?',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.accent,
          side: const BorderSide(color: AppColors.accent, width: 2),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: AppColors.accent.withValues(alpha: 0.1),
        ),
      ),
    );
  }

  Widget _buildFeedbackOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: Colors.black.withValues(alpha: 0.3),
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: _feedbackIsCorrect ? AppColors.success : AppColors.error,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: (_feedbackIsCorrect ? AppColors.success : AppColors.error).withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _feedbackIsCorrect ? '🎉' : '😊',
                    style: const TextStyle(fontSize: 60),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _feedbackMessage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ).animate().scale(curve: Curves.bounceOut),
          ),
        ),
      ),
    );
  }

  Widget _buildScorePop() {
    return Positioned(
      top: 100,
      right: 30,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _scorePopController,
          builder: (context, child) {
            return Opacity(
              opacity: (1 - _scorePopController.value).clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, -60 * _scorePopController.value),
                child: child,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: AppColors.accent.withValues(alpha: 0.5), blurRadius: 10),
              ],
            ),
            child: Text(
              '+$_lastScoreGain ⭐',
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
