import 'package:flutter_test/flutter_test.dart';
import 'package:math_buddy/models/question_model.dart';
import 'package:math_buddy/services/question_generator_service.dart';

void main() {
  late QuestionGeneratorService generator;

  setUp(() {
    generator = QuestionGeneratorService();
  });

  group('QuestionGenerator - Addition', () {
    test('generates valid addition question', () {
      final q = generator.generate(
        operation: MathOperation.addition,
        difficulty: Difficulty.easy,
        level: 1,
      );
      expect(q.operation, MathOperation.addition);
      expect(q.operator, '+');
      expect(q.correctAnswer, q.operand1 + q.operand2);
    });

    test('answer is always sum of operands', () {
      for (int i = 0; i < 10; i++) {
        final q = generator.generate(operation: MathOperation.addition, difficulty: Difficulty.easy, level: 1);
        expect(q.correctAnswer, q.operand1 + q.operand2);
      }
    });
  });

  group('QuestionGenerator - Subtraction', () {
    test('generates valid subtraction question', () {
      final q = generator.generate(
        operation: MathOperation.subtraction,
        difficulty: Difficulty.easy,
        level: 1,
      );
      expect(q.operation, MathOperation.subtraction);
      expect(q.operator, '-');
      expect(q.correctAnswer, q.operand1 - q.operand2);
    });

    test('no negative answers for level 1-3', () {
      for (int i = 0; i < 20; i++) {
        final q = generator.generate(operation: MathOperation.subtraction, difficulty: Difficulty.easy, level: 1);
        expect(q.correctAnswer, greaterThanOrEqualTo(0));
      }
    });
  });

  group('QuestionGenerator - Multiplication', () {
    test('generates valid multiplication question', () {
      final q = generator.generate(
        operation: MathOperation.multiplication,
        difficulty: Difficulty.easy,
        level: 3,
      );
      expect(q.operation, MathOperation.multiplication);
      expect(q.operator, '×');
      expect(q.correctAnswer, q.operand1 * q.operand2);
    });
  });

  group('QuestionGenerator - Division', () {
    test('generates clean division (no fractions)', () {
      for (int i = 0; i < 20; i++) {
        final q = generator.generate(operation: MathOperation.division, difficulty: Difficulty.easy, level: 4);
        expect(q.correctAnswer, isA<int>());
        expect(q.operand1 % q.operand2, 0);
      }
    });

    test('division answer is correct', () {
      final q = generator.generate(operation: MathOperation.division, difficulty: Difficulty.easy, level: 4);
      expect(q.correctAnswer, q.operand1 ~/ q.operand2);
    });
  });

  group('QuestionGenerator - Batch', () {
    test('generates correct number of questions', () {
      final batch = generator.generateBatch(
        operation: MathOperation.addition,
        difficulty: Difficulty.easy,
        level: 1,
        count: 10,
      );
      expect(batch.length, 10);
    });

    test('all batch questions have valid answers', () {
      final batch = generator.generateBatch(
        operation: MathOperation.multiplication,
        difficulty: Difficulty.medium,
        level: 3,
        count: 10,
      );
      for (final q in batch) {
        expect(q.correctAnswer, q.operand1 * q.operand2);
      }
    });
  });

  group('Score Calculation', () {
    test('base score is 10', () {
      expect(generator.calculateScore(10, 1), 10);
    });

    test('2x combo doubles score', () {
      expect(generator.calculateScore(10, 2), 20);
    });

    test('3x combo triples score', () {
      expect(generator.calculateScore(10, 3), 30);
    });

    test('5x combo gives 5x score', () {
      expect(generator.calculateScore(10, 5), 50);
    });

    test('6+ combo still gives 5x score', () {
      expect(generator.calculateScore(10, 6), 50);
      expect(generator.calculateScore(10, 10), 50);
    });
  });

  group('Answer Validation', () {
    test('validates correct answer', () {
      final q = QuestionModel(
        id: 'test',
        operation: MathOperation.addition,
        operand1: 5,
        operand2: 3,
        operator: '+',
        correctAnswer: 8,
        difficulty: Difficulty.easy,
        level: 1,
      );
      expect(generator.validateAnswer(q, 8), true);
    });

    test('rejects wrong answer', () {
      final q = QuestionModel(
        id: 'test',
        operation: MathOperation.addition,
        operand1: 5,
        operand2: 3,
        operator: '+',
        correctAnswer: 8,
        difficulty: Difficulty.easy,
        level: 1,
      );
      expect(generator.validateAnswer(q, 7), false);
      expect(generator.validateAnswer(q, 9), false);
    });
  });

  group('Hints', () {
    test('provides 3 hints for multiplication', () {
      final q = QuestionModel(
        id: 'test',
        operation: MathOperation.multiplication,
        operand1: 8,
        operand2: 3,
        operator: '×',
        correctAnswer: 24,
        difficulty: Difficulty.easy,
        level: 3,
      );
      final hints = generator.getHints(q);
      expect(hints.length, 3);
    });

    test('provides hints for division', () {
      final q = QuestionModel(
        id: 'test',
        operation: MathOperation.division,
        operand1: 12,
        operand2: 4,
        operator: '÷',
        correctAnswer: 3,
        difficulty: Difficulty.easy,
        level: 4,
      );
      final hints = generator.getHints(q);
      expect(hints.isNotEmpty, true);
    });
  });
}
