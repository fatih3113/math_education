import { Injectable, Inject } from '@nestjs/common';
import { v4 as uuidv4 } from 'uuid';

export interface Achievement {
  id: string;
  name: string;
  description: string;
  icon: string;
  category: string;
  requiredCount: number;
}

export interface UserAchievement {
  userId: string;
  achievementId: string;
  unlockedAt: string;
  isUnlocked: boolean;
}

const DEFAULT_ACHIEVEMENTS: Achievement[] = [
  { id: 'first_answer', name: 'First Answer', description: 'Soal pertama berhasil dijawab!', icon: '🏆', category: 'general', requiredCount: 1 },
  { id: 'points_100', name: '100 Points', description: 'Mendapatkan 100 poin', icon: '⭐', category: 'points', requiredCount: 100 },
  { id: 'points_500', name: '500 Points', description: 'Mendapatkan 500 poin', icon: '💫', category: 'points', requiredCount: 500 },
  { id: 'streak_5', name: '5 Streak', description: '5 jawaban benar berturut-turut!', icon: '🔥', category: 'streak', requiredCount: 5 },
  { id: 'streak_10', name: '10 Streak', description: '10 jawaban benar berturut-turut!', icon: '💥', category: 'streak', requiredCount: 10 },
  { id: 'addition_master', name: 'Addition Master', description: 'Menyelesaikan 20 soal penjumlahan', icon: '➕', category: 'addition', requiredCount: 20 },
  { id: 'subtraction_master', name: 'Subtraction Master', description: 'Menyelesaikan 20 soal pengurangan', icon: '➖', category: 'subtraction', requiredCount: 20 },
  { id: 'multiplication_master', name: 'Multiplication Master', description: 'Menyelesaikan 20 soal perkalian', icon: '✖️', category: 'multiplication', requiredCount: 20 },
  { id: 'division_master', name: 'Division Master', description: 'Menyelesaikan 20 soal pembagian', icon: '➗', category: 'division', requiredCount: 20 },
  { id: 'math_master', name: 'Math Master', description: 'Menyelesaikan semua kategori dasar!', icon: '🎓', category: 'general', requiredCount: 1 },
  { id: 'speed_demon', name: 'Speed Demon', description: 'Menjawab soal dalam 5 detik', icon: '⚡', category: 'speed', requiredCount: 5 },
  { id: 'perfect_game', name: 'Perfect Game', description: 'Sempurna! 10/10 benar tanpa bantuan', icon: '💎', category: 'perfect', requiredCount: 1 },
];

@Injectable()
export class AchievementService {
  private readonly userAchievements = new Map<string, Set<string>>();

  constructor(
    @Inject('FIRESTORE') private readonly firestore: FirebaseFirestore.Firestore | null,
  ) {}

  async getUserAchievements(userId: string): Promise<Array<Achievement & { isUnlocked: boolean; unlockedAt?: string }>> {
    const unlockedIds = await this.getUnlockedAchievementIds(userId);

    return DEFAULT_ACHIEVEMENTS.map((achievement) => {
      const isUnlocked = unlockedIds.has(achievement.id);
      return {
        ...achievement,
        isUnlocked,
        unlockedAt: isUnlocked ? new Date().toISOString() : undefined,
      };
    });
  }

  async unlockAchievement(userId: string, achievementId: string): Promise<Achievement & { isUnlocked: boolean; unlockedAt: string }> {
    const achievement = DEFAULT_ACHIEVEMENTS.find((a) => a.id === achievementId);
    if (!achievement) {
      throw new Error(`Achievement ${achievementId} not found`);
    }

    const unlockedAt = new Date().toISOString();

    if (this.firestore) {
      await this.firestore.collection('user_achievements').add({
        userId,
        achievementId,
        unlockedAt,
      });
    } else {
      const userSet = this.userAchievements.get(userId) || new Set<string>();
      userSet.add(achievementId);
      this.userAchievements.set(userId, userSet);
    }

    return { ...achievement, isUnlocked: true, unlockedAt };
  }

  private async getUnlockedAchievementIds(userId: string): Promise<Set<string>> {
    if (this.firestore) {
      const snapshot = await this.firestore
        .collection('user_achievements')
        .where('userId', '==', userId)
        .get();
      return new Set(snapshot.docs.map((doc) => doc.data().achievementId as string));
    }
    return this.userAchievements.get(userId) || new Set<string>();
  }

  getAllAchievements(): Achievement[] {
    return DEFAULT_ACHIEVEMENTS;
  }
}
