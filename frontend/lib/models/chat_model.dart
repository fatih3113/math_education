import 'package:equatable/equatable.dart';

enum ChatRole { user, assistant, system }

class ChatMessageModel extends Equatable {
  final String id;
  final String conversationId;
  final ChatRole role;
  final String message;
  final DateTime createdAt;

  const ChatMessageModel({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.message,
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      role: ChatRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => ChatRole.user,
      ),
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'role': role.name,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, conversationId, role, message, createdAt];
}

class ConversationModel extends Equatable {
  final String id;
  final String userId;
  final String? questionId;
  final List<ChatMessageModel> messages;
  final DateTime createdAt;

  const ConversationModel({
    required this.id,
    required this.userId,
    this.questionId,
    this.messages = const [],
    required this.createdAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      questionId: json['questionId'] as String?,
      messages: (json['messages'] as List<dynamic>?)
              ?.map((m) => ChatMessageModel.fromJson(m as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, userId, questionId, messages, createdAt];
}
