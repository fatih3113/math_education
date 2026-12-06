import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final int totalScore;
  final int currentLevel;
  final int streak;
  final int totalCorrect;
  final int totalQuestions;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.totalScore = 0,
    this.currentLevel = 1,
    this.streak = 0,
    this.totalCorrect = 0,
    this.totalQuestions = 0,
    required this.createdAt,
  });

  double get accuracy =>
      totalQuestions == 0 ? 0 : (totalCorrect / totalQuestions) * 100;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
      currentLevel: (json['currentLevel'] as num?)?.toInt() ?? 1,
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      totalCorrect: (json['totalCorrect'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'totalScore': totalScore,
      'currentLevel': currentLevel,
      'streak': streak,
      'totalCorrect': totalCorrect,
      'totalQuestions': totalQuestions,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    int? totalScore,
    int? currentLevel,
    int? streak,
    int? totalCorrect,
    int? totalQuestions,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      totalScore: totalScore ?? this.totalScore,
      currentLevel: currentLevel ?? this.currentLevel,
      streak: streak ?? this.streak,
      totalCorrect: totalCorrect ?? this.totalCorrect,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, email, totalScore, currentLevel, streak, totalCorrect, totalQuestions, createdAt];
}
