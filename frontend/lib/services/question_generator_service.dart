import 'dart:math';
import '../../models/question_model.dart';
import 'package:uuid/uuid.dart';

/// Generates math questions based on operation, difficulty, and level.
/// All questions are generated locally, no network needed.
class QuestionGeneratorService {
  final _random = Random();
  final _uuid = const Uuid();

  /// Recent questions to avoid repetition
  final List<String> _recentQuestionKeys = [];
  static const int _maxRecentCount = 10;

  /// Generate a single question
  QuestionModel generate({
    required MathOperation operation,
    required Difficulty difficulty,
    required int level,
  }) {
    if (operation == MathOperation.mixed) {
      final ops = [
        MathOperation.addition,
        MathOperation.subtraction,
        MathOperation.multiplication,
        MathOperation.division,
      ];
      final selectedOp = ops[_random.nextInt(ops.length)];
      return _generateForOperation(selectedOp, difficulty, level);
    }
    return _generateForOperation(operation, difficulty, level);
  }

  /// Generate a batch of questions for a session (no immediate repeats)
  List<QuestionModel> generateBatch({
    required MathOperation operation,
    required Difficulty difficulty,
    required int level,
    int count = 10,
  }) {
    _recentQuestionKeys.clear();
    final questions = <QuestionModel>[];
    for (int i = 0; i < count; i++) {
      QuestionModel q;
      int attempts = 0;
      do {
        q = generate(operation: operation, difficulty: difficulty, level: level);
        attempts++;
      } while (_recentQuestionKeys.contains(q.questionText) && attempts < 20);
      
      questions.add(q);
      _recentQuestionKeys.add(q.questionText);
      if (_recentQuestionKeys.length > _maxRecentCount) {
        _recentQuestionKeys.removeAt(0);
      }
    }
    return questions;
  }

  QuestionModel _generateForOperation(
    MathOperation operation,
    Difficulty difficulty,
    int level,
  ) {
    switch (operation) {
      case MathOperation.addition:
        return _generateAddition(difficulty, level);
      case MathOperation.subtraction:
        return _generateSubtraction(difficulty, level);
      case MathOperation.multiplication:
        return _generateMultiplication(difficulty, level);
      case MathOperation.division:
        return _generateDivision(difficulty, level);
      case MathOperation.mixed:
        return _generateAddition(difficulty, level);
    }
  }

  QuestionModel _generateAddition(Difficulty difficulty, int level) {
    final range = _getRangeForDifficulty('addition', difficulty, level);
    final a = _randomInRange(range[0], range[1]);
    final b = _randomInRange(range[0], range[1]);
    return QuestionModel(
      id: _uuid.v4(),
      operation: MathOperation.addition,
      operand1: a,
      operand2: b,
      operator: '+',
      correctAnswer: a + b,
      difficulty: difficulty,
      level: level,
    );
  }

  QuestionModel _generateSubtraction(Difficulty difficulty, int level) {
    final range = _getRangeForDifficulty('subtraction', difficulty, level);
    int a = _randomInRange(range[0], range[1]);
    int b = _randomInRange(range[0], range[1]);
    // Ensure no negative results for basic levels
    if (level <= 3 && a < b) {
      final temp = a;
      a = b;
      b = temp;
    }
    if (a == b) b = max(0, b - 1);
    return QuestionModel(
      id: _uuid.v4(),
      operation: MathOperation.subtraction,
      operand1: a,
      operand2: b,
      operator: '-',
      correctAnswer: a - b,
      difficulty: difficulty,
      level: level,
    );
  }

  QuestionModel _generateMultiplication(Difficulty difficulty, int level) {
    final range = _getRangeForDifficulty('multiplication', difficulty, level);
    final a = _randomInRange(range[0], range[1]);
    final b = _randomInRange(1, range[1]);
    return QuestionModel(
      id: _uuid.v4(),
      operation: MathOperation.multiplication,
      operand1: a,
      operand2: b,
      operator: '×',
      correctAnswer: a * b,
      difficulty: difficulty,
      level: level,
    );
  }

  QuestionModel _generateDivision(Difficulty difficulty, int level) {
    final range = _getRangeForDifficulty('division', difficulty, level);
    // Generate divisor first, then multiply to ensure clean division
    final divisor = _randomInRange(2, range[1]);
    final quotient = _randomInRange(1, range[1]);
    final dividend = divisor * quotient;
    return QuestionModel(
      id: _uuid.v4(),
      operation: MathOperation.division,
      operand1: dividend,
      operand2: divisor,
      operator: '÷',
      correctAnswer: quotient,
      difficulty: difficulty,
      level: level,
    );
  }

  List<int> _getRangeForDifficulty(
    String operation,
    Difficulty difficulty,
    int level,
  ) {
    // Base ranges
    const baseRanges = {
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
        'easy': [2, 5],
        'medium': [2, 10],
        'hard': [5, 20],
      },
      'division': {
        'easy': [1, 5],
        'medium': [2, 10],
        'hard': [5, 20],
      },
    };

    final opRanges = baseRanges[operation];
    if (opRanges == null) return [1, 10];
    
    final diffRanges = opRanges[difficulty.name];
    if (diffRanges == null) return [1, 10];
    
    // Scale by level
    final levelMultiplier = 1.0 + (level - 1) * 0.3;
    return [
      diffRanges[0],
      (diffRanges[1] * levelMultiplier).round(),
    ];
  }

  int _randomInRange(int min, int max) {
    if (max <= min) return min;
    return min + _random.nextInt(max - min + 1);
  }

  /// Validate answer
  bool validateAnswer(QuestionModel question, int userAnswer) {
    return userAnswer == question.correctAnswer;
  }

  /// Calculate score with combo multiplier
  int calculateScore(int basePoints, int combo) {
    double multiplier = 1.0;
    if (combo >= 5) {
      multiplier = 5.0;
    } else if (combo >= 3) {
      multiplier = 3.0;
    } else if (combo >= 2) {
      multiplier = 2.0;
    }
    return (basePoints * multiplier).round();
  }

  /// Get hints for a question
  List<String> getHints(QuestionModel question) {
    switch (question.operation) {
      case MathOperation.addition:
        return _getAdditionHints(question);
      case MathOperation.subtraction:
        return _getSubtractionHints(question);
      case MathOperation.multiplication:
        return _getMultiplicationHints(question);
      case MathOperation.division:
        return _getDivisionHints(question);
      case MathOperation.mixed:
        return ['Perhatikan tanda operasi matematikanya.'];
    }
  }

  List<String> _getAdditionHints(QuestionModel q) {
    return [
      'Penjumlahan berarti menggabungkan dua bilangan. 💡',
      'Coba hitung ${q.operand1} ditambah ${q.operand2} secara bertahap.',
      '${q.operand1} + ${q.operand2} = ${q.operand1 + q.operand2 ~/ 2} + ... Tinggal sedikit lagi!',
    ];
  }

  List<String> _getSubtractionHints(QuestionModel q) {
    return [
      'Pengurangan berarti mengambil sebagian dari bilangan. 💡',
      'Mulai dari ${q.operand1} lalu kurangi ${q.operand2}.',
      '${q.operand1} - ${q.operand2} = ? Coba hitung mundur dari ${q.operand1}.',
    ];
  }

  List<String> _getMultiplicationHints(QuestionModel q) {
    final sumStr = List.generate(q.operand2, (_) => q.operand1.toString()).join(' + ');
    return [
      'Perkalian bisa dilakukan dengan penjumlahan berulang. 💡',
      '${q.operand1} × ${q.operand2} berarti $sumStr',
      'Jawaban: ${q.operand1} dijumlahkan ${q.operand2} kali = ${q.correctAnswer}',
    ];
  }

  List<String> _getDivisionHints(QuestionModel q) {
    return [
      'Pembagian adalah kebalikan dari perkalian. 💡',
      '${q.operand1} ÷ ${q.operand2} berarti membagi ${q.operand1} menjadi ${q.operand2} kelompok.',
      'Berapa × ${q.operand2} = ${q.operand1}? Jawabannya adalah ${q.correctAnswer}.',
    ];
  }
}
