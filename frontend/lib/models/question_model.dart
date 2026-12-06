import 'package:equatable/equatable.dart';

enum MathOperation {
  addition,
  subtraction,
  multiplication,
  division,
  mixed,
}

extension MathOperationExtension on MathOperation {
  String get symbol {
    switch (this) {
      case MathOperation.addition: return '+';
      case MathOperation.subtraction: return '-';
      case MathOperation.multiplication: return '×';
      case MathOperation.division: return '÷';
      case MathOperation.mixed: return '?';
    }
  }

  String get name {
    switch (this) {
      case MathOperation.addition: return 'addition';
      case MathOperation.subtraction: return 'subtraction';
      case MathOperation.multiplication: return 'multiplication';
      case MathOperation.division: return 'division';
      case MathOperation.mixed: return 'mixed';
    }
  }

  String get displayName {
    switch (this) {
      case MathOperation.addition: return 'Penjumlahan';
      case MathOperation.subtraction: return 'Pengurangan';
      case MathOperation.multiplication: return 'Perkalian';
      case MathOperation.division: return 'Pembagian';
      case MathOperation.mixed: return 'Campuran';
    }
  }

  static MathOperation fromString(String value) {
    return MathOperation.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MathOperation.addition,
    );
  }
}

enum Difficulty { easy, medium, hard }

extension DifficultyExtension on Difficulty {
  String get name {
    switch (this) {
      case Difficulty.easy: return 'easy';
      case Difficulty.medium: return 'medium';
      case Difficulty.hard: return 'hard';
    }
  }

  String get displayName {
    switch (this) {
      case Difficulty.easy: return 'Mudah';
      case Difficulty.medium: return 'Sedang';
      case Difficulty.hard: return 'Sulit';
    }
  }
}

class QuestionModel extends Equatable {
  final String id;
  final MathOperation operation;
  final int operand1;
  final int operand2;
  final String operator;
  final int correctAnswer;
  final Difficulty difficulty;
  final int level;

  const QuestionModel({
    required this.id,
    required this.operation,
    required this.operand1,
    required this.operand2,
    required this.operator,
    required this.correctAnswer,
    required this.difficulty,
    required this.level,
  });

  String get questionText => '$operand1 $operator $operand2 = ?';

  String get displayQuestion => '$operand1 $operator $operand2';

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      operation: MathOperationExtension.fromString(json['operation'] as String),
      operand1: (json['operand1'] as num).toInt(),
      operand2: (json['operand2'] as num).toInt(),
      operator: json['operator'] as String,
      correctAnswer: (json['correctAnswer'] as num).toInt(),
      difficulty: Difficulty.values.firstWhere(
        (e) => e.name == json['difficulty'],
        orElse: () => Difficulty.easy,
      ),
      level: (json['level'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'operation': operation.name,
      'operand1': operand1,
      'operand2': operand2,
      'operator': operator,
      'correctAnswer': correctAnswer,
      'difficulty': difficulty.name,
      'level': level,
    };
  }

  @override
  List<Object?> get props => [id, operation, operand1, operand2, correctAnswer, difficulty, level];
}
