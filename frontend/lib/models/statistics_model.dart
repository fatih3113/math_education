import 'package:equatable/equatable.dart';

class StatisticsModel extends Equatable {
  final String userId;
  final int totalQuestions;
  final int totalCorrect;
  final int totalWrong;
  final int totalScore;
  final int currentStreak;
  final int maxStreak;
  final Map<String, OperationStats> operationStats;
  final List<DailyProgress> dailyProgress;

  const StatisticsModel({
    required this.userId,
    this.totalQuestions = 0,
    this.totalCorrect = 0,
    this.totalWrong = 0,
    this.totalScore = 0,
    this.currentStreak = 0,
    this.maxStreak = 0,
    this.operationStats = const {},
    this.dailyProgress = const [],
  });

  double get accuracy =>
      totalQuestions == 0 ? 0 : (totalCorrect / totalQuestions) * 100;

  factory StatisticsModel.fromJson(Map<String, dynamic> json) {
    return StatisticsModel(
      userId: json['userId'] as String,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      totalCorrect: (json['totalCorrect'] as num?)?.toInt() ?? 0,
      totalWrong: (json['totalWrong'] as num?)?.toInt() ?? 0,
      totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      maxStreak: (json['maxStreak'] as num?)?.toInt() ?? 0,
      operationStats: (json['operationStats'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(
              key,
              OperationStats.fromJson(value as Map<String, dynamic>),
            ),
          ) ??
          {},
      dailyProgress: (json['dailyProgress'] as List<dynamic>?)
              ?.map((d) => DailyProgress.fromJson(d as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [userId, totalQuestions, totalCorrect, totalScore, currentStreak];
}

class OperationStats extends Equatable {
  final String operation;
  final int totalQuestions;
  final int totalCorrect;
  final int totalScore;

  const OperationStats({
    required this.operation,
    this.totalQuestions = 0,
    this.totalCorrect = 0,
    this.totalScore = 0,
  });

  double get accuracy =>
      totalQuestions == 0 ? 0 : (totalCorrect / totalQuestions) * 100;

  factory OperationStats.fromJson(Map<String, dynamic> json) {
    return OperationStats(
      operation: json['operation'] as String,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      totalCorrect: (json['totalCorrect'] as num?)?.toInt() ?? 0,
      totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [operation, totalQuestions, totalCorrect];
}

class DailyProgress extends Equatable {
  final DateTime date;
  final int questionsAnswered;
  final int correctAnswers;
  final int score;

  const DailyProgress({
    required this.date,
    this.questionsAnswered = 0,
    this.correctAnswers = 0,
    this.score = 0,
  });

  factory DailyProgress.fromJson(Map<String, dynamic> json) {
    return DailyProgress(
      date: DateTime.parse(json['date'] as String),
      questionsAnswered: (json['questionsAnswered'] as num?)?.toInt() ?? 0,
      correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
      score: (json['score'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [date, questionsAnswered, correctAnswers, score];
}
