import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/chat_model.dart';
import '../../../models/question_model.dart';
import '../../../repositories/chatbot_repository.dart';
import '../../../services/api_service.dart';
import '../../../services/storage/storage_service.dart';
import '../../../models/user_model.dart';

class ChatbotScreen extends StatefulWidget {
  final Map<String, dynamic>? questionContext;
  final bool isBottomSheet;

  const ChatbotScreen({
    super.key,
    this.questionContext,
    this.isBottomSheet = false,
  });

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _uuid = const Uuid();

  late final ChatbotRepository _chatbotRepo;
  late final StorageService _storage;

  final List<ChatMessageModel> _messages = [];
  bool _isTyping = false;
  int _hintCount = 0;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _storage = StorageService();
    _initRepo();
    _addWelcomeMessage();
  }

  Future<void> _initRepo() async {
    await _storage.init();
    _user = await _storage.getUser();
    _chatbotRepo = ChatbotRepository(
      apiService: ApiService(storageService: _storage),
    );
  }

  void _addWelcomeMessage() {
    final ctx = widget.questionContext;
    String welcome;
    if (ctx != null) {
      welcome = 'Halo! Saya Math Buddy 🤖\n\n'
          'Saya lihat kamu sedang mengerjakan soal:\n'
          '**${ctx['question']} = ?**\n\n'
          'Jangan khawatir, saya akan bantu kamu memahaminya! 😊\n'
          'Ceritakan apa yang membingungkan kamu?';
    } else {
      welcome = 'Halo! Saya Math Buddy 🤖\n\n'
          'Saya siap membantu kamu belajar matematika!\n\n'
          'Tanyakan apa saja tentang penjumlahan, pengurangan, perkalian, atau pembagian ya! 😊';
    }

    _messages.add(ChatMessageModel(
      id: _uuid.v4(),
      conversationId: 'welcome',
      role: ChatRole.assistant,
      message: welcome,
      createdAt: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isTyping) return;

    final userMsg = ChatMessageModel(
      id: _uuid.v4(),
      conversationId: 'chat',
      role: ChatRole.user,
      message: text,
      createdAt: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _isTyping = true;
    });
    _textController.clear();
    _scrollToBottom();

    try {
      // Build a QuestionModel from context if available
      QuestionModel? question;
      final ctx = widget.questionContext;
      if (ctx != null) {
        question = QuestionModel(
          id: _uuid.v4(),
          operation: MathOperationExtension.fromString(ctx['operation'] as String? ?? 'addition'),
          operand1: ctx['operand1'] as int? ?? 0,
          operand2: ctx['operand2'] as int? ?? 0,
          operator: _getOperatorSymbol(ctx['operation'] as String? ?? 'addition'),
          correctAnswer: ctx['correctAnswer'] as int? ?? 0,
          difficulty: Difficulty.values.firstWhere(
            (d) => d.name == (ctx['difficulty'] as String? ?? 'easy'),
            orElse: () => Difficulty.easy,
          ),
          level: ctx['level'] as int? ?? 1,
        );
      }

      question ??= QuestionModel(
        id: _uuid.v4(),
        operation: MathOperation.addition,
        operand1: 0,
        operand2: 0,
        operator: '+',
        correctAnswer: 0,
        difficulty: Difficulty.easy,
        level: 1,
      );

      _hintCount++;
      final response = await _chatbotRepo.sendMessage(
        userId: _user?.id ?? 'guest',
        message: text,
        question: question,
        userAnswer: ctx?['userAnswer'] as int?,
        attempt: ctx?['attempt'] as int? ?? 1,
        hintCount: _hintCount,
      );

      if (mounted) {
        setState(() {
          _messages.add(response);
          _isTyping = false;
        });
        _scrollToBottom();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessageModel(
            id: _uuid.v4(),
            conversationId: 'error',
            role: ChatRole.assistant,
            message: 'Maaf, Math Buddy sedang tidak tersedia. Coba lagi nanti ya! 😅',
            createdAt: DateTime.now(),
          ));
        });
      }
    }
  }

  String _getOperatorSymbol(String operation) {
    switch (operation) {
      case 'addition': return '+';
      case 'subtraction': return '-';
      case 'multiplication': return '×';
      case 'division': return '÷';
      default: return '+';
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isBottomSheet) {
      return _buildBottomSheetContent();
    }
    return Scaffold(
      backgroundColor: const Color(0xFF1A1035),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1035),
        title: _buildAppBarTitle(),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBottomSheetContent() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1035),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: _buildAppBarTitle(),
          ),
          const Divider(color: Colors.white12),
          // Chat content
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildAppBarTitle() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Text('🤖', style: TextStyle(fontSize: 20)),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Math Buddy',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Tutor Matematikamu',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontFamily: 'Nunito',
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            '● Online',
            style: TextStyle(
              color: AppColors.success,
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        // Context card
        if (widget.questionContext != null) _buildContextCard(),
        // Messages
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _messages.length + (_isTyping ? 1 : 0),
            itemBuilder: (context, i) {
              if (_isTyping && i == _messages.length) {
                return _buildTypingIndicator();
              }
              return _buildMessageBubble(_messages[i]);
            },
          ),
        ),
        // Hint buttons
        _buildHintButtons(),
        // Input
        _buildInputArea(),
      ],
    );
  }

  Widget _buildContextCard() {
    final ctx = widget.questionContext!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Text('📝', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Soal: ${ctx['question']} = ?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Level ${ctx['level']} • ${ctx['difficulty'] == 'easy' ? 'Mudah' : ctx['difficulty'] == 'medium' ? 'Sedang' : 'Sulit'}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontFamily: 'Nunito',
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel message) {
    final isUser = message.role == ChatRole.user;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Center(child: Text('🤖', style: TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.primary
                    : Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isUser ? 20 : 4),
                  topRight: Radius.circular(isUser ? 4 : 20),
                  bottomLeft: const Radius.circular(20),
                  bottomRight: const Radius.circular(20),
                ),
              ),
              child: Text(
                message.message,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.secondary,
              child: const Text('👦', style: TextStyle(fontSize: 18)),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(
      begin: isUser ? 0.1 : -0.1,
      end: 0,
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
            child: const Center(child: Text('🤖', style: TextStyle(fontSize: 18))),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 8, height: 8,
                  decoration: const BoxDecoration(color: Colors.white54, shape: BoxShape.circle),
                )
                    .animate(onPlay: (c) => c.repeat())
                    .fadeIn(delay: Duration(milliseconds: i * 200))
                    .then()
                    .fadeOut(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHintButtons() {
    final hints = [
      '💡 Kasih petunjuk',
      '🤔 Aku bingung',
      '🔄 Cara lain?',
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: hints.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) => ActionChip(
          label: Text(hints[i], style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 13)),
          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
          labelStyle: const TextStyle(color: Colors.white),
          onPressed: () {
            _textController.text = hints[i].replaceAll(RegExp(r'[💡🤔🔄] '), '');
            _sendMessage();
          },
          side: const BorderSide(color: Colors.transparent),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              style: const TextStyle(color: Colors.white, fontFamily: 'Nunito'),
              maxLines: null,
              decoration: InputDecoration(
                hintText: 'Tanya Math Buddy...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontFamily: 'Nunito'),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: IconButton(
              onPressed: _isTyping ? null : _sendMessage,
              icon: _isTyping
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded, color: AppColors.primary),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                padding: const EdgeInsets.all(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
