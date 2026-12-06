import 'package:equatable/equatable.dart';

class AchievementModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String category;
  final int requiredCount;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const AchievementModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.requiredCount,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  factory AchievementModel.fromJson(Map<String, dynamic> json) {
    return AchievementModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      category: json['category'] as String? ?? 'general',
      requiredCount: (json['requiredCount'] as num?)?.toInt() ?? 1,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'category': category,
      'requiredCount': requiredCount,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
    };
  }

  AchievementModel copyWith({
    bool? isUnlocked,
    DateTime? unlockedAt,
  }) {
    return AchievementModel(
      id: id,
      name: name,
      description: description,
      icon: icon,
      category: category,
      requiredCount: requiredCount,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  @override
  List<Object?> get props => [id, name, isUnlocked, unlockedAt];
}

// Predefined achievements
class DefaultAchievements {
  static List<AchievementModel> get all => [
    const AchievementModel(
      id: 'first_answer',
      name: 'First Answer',
      description: 'Soal pertama berhasil dijawab!',
      icon: '🏆',
      category: 'general',
      requiredCount: 1,
    ),
    const AchievementModel(
      id: 'points_100',
      name: '100 Points',
      description: 'Mendapatkan 100 poin',
      icon: '⭐',
      category: 'points',
      requiredCount: 100,
    ),
    const AchievementModel(
      id: 'points_500',
      name: '500 Points',
      description: 'Mendapatkan 500 poin',
      icon: '💫',
      category: 'points',
      requiredCount: 500,
    ),
    const AchievementModel(
      id: 'streak_5',
      name: '5 Streak',
      description: '5 jawaban benar berturut-turut!',
      icon: '🔥',
      category: 'streak',
      requiredCount: 5,
    ),
    const AchievementModel(
      id: 'streak_10',
      name: '10 Streak',
      description: '10 jawaban benar berturut-turut!',
      icon: '💥',
      category: 'streak',
      requiredCount: 10,
    ),
    const AchievementModel(
      id: 'addition_master',
      name: 'Addition Master',
      description: 'Menyelesaikan 20 soal penjumlahan',
      icon: '➕',
      category: 'addition',
      requiredCount: 20,
    ),
    const AchievementModel(
      id: 'subtraction_master',
      name: 'Subtraction Master',
      description: 'Menyelesaikan 20 soal pengurangan',
      icon: '➖',
      category: 'subtraction',
      requiredCount: 20,
    ),
    const AchievementModel(
      id: 'multiplication_master',
      name: 'Multiplication Master',
      description: 'Menyelesaikan 20 soal perkalian',
      icon: '✖️',
      category: 'multiplication',
      requiredCount: 20,
    ),
    const AchievementModel(
      id: 'division_master',
      name: 'Division Master',
      description: 'Menyelesaikan 20 soal pembagian',
      icon: '➗',
      category: 'division',
      requiredCount: 20,
    ),
    const AchievementModel(
      id: 'math_master',
      name: 'Math Master',
      description: 'Menyelesaikan semua kategori dasar!',
      icon: '🎓',
      category: 'general',
      requiredCount: 1,
    ),
    const AchievementModel(
      id: 'speed_demon',
      name: 'Speed Demon',
      description: 'Menjawab soal dalam 5 detik',
      icon: '⚡',
      category: 'speed',
      requiredCount: 5,
    ),
    const AchievementModel(
      id: 'perfect_game',
      name: 'Perfect Game',
      description: 'Sempurna! 10/10 benar tanpa bantuan',
      icon: '💎',
      category: 'perfect',
      requiredCount: 1,
    ),
  ];
}
