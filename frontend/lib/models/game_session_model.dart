import 'package:equatable/equatable.dart';
import 'question_model.dart';

class GameSessionModel extends Equatable {
  final String id;
  final String userId;
  final int level;
  final String operation;
  final String difficulty;
  final int score;
  final int correct;
  final int wrong;
  final int hintsUsed;
  final int bestCombo;
  final int totalTimeSeconds;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final bool isCompleted;

  const GameSessionModel({
    required this.id,
    required this.userId,
    required this.level,
    required this.operation,
    required this.difficulty,
    this.score = 0,
    this.correct = 0,
    this.wrong = 0,
    this.hintsUsed = 0,
    this.bestCombo = 0,
    this.totalTimeSeconds = 0,
    required this.startedAt,
    this.finishedAt,
    this.isCompleted = false,
  });

  double get accuracy {
    final total = correct + wrong;
    return total == 0 ? 0 : (correct / total) * 100;
  }

  factory GameSessionModel.fromJson(Map<String, dynamic> json) {
    return GameSessionModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      level: (json['level'] as num).toInt(),
      operation: json['operation'] as String,
      difficulty: json['difficulty'] as String,
      score: (json['score'] as num?)?.toInt() ?? 0,
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      wrong: (json['wrong'] as num?)?.toInt() ?? 0,
      hintsUsed: (json['hintsUsed'] as num?)?.toInt() ?? 0,
      bestCombo: (json['bestCombo'] as num?)?.toInt() ?? 0,
      totalTimeSeconds: (json['totalTimeSeconds'] as num?)?.toInt() ?? 0,
      startedAt: DateTime.parse(json['startedAt'] as String),
      finishedAt: json['finishedAt'] != null
          ? DateTime.parse(json['finishedAt'] as String)
          : null,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'level': level,
      'operation': operation,
      'difficulty': difficulty,
      'score': score,
      'correct': correct,
      'wrong': wrong,
      'hintsUsed': hintsUsed,
      'bestCombo': bestCombo,
      'totalTimeSeconds': totalTimeSeconds,
      'startedAt': startedAt.toIso8601String(),
      'finishedAt': finishedAt?.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  @override
  List<Object?> get props => [id, userId, level, operation, difficulty, score, correct, wrong];
}

class AnswerHistoryModel extends Equatable {
  final String id;
  final String userId;
  final QuestionModel question;
  final int userAnswer;
  final bool isCorrect;
  final int attempt;
  final bool usedHint;
  final int responseTimeMs;
  final DateTime createdAt;

  const AnswerHistoryModel({
    required this.id,
    required this.userId,
    required this.question,
    required this.userAnswer,
    required this.isCorrect,
    required this.attempt,
    required this.usedHint,
    required this.responseTimeMs,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, question, userAnswer, isCorrect, attempt];
}
