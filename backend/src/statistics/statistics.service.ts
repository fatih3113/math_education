import { Injectable, Inject, Logger } from '@nestjs/common';

export interface UserStatistics {
  userId: string;
  totalQuestions: number;
  totalCorrect: number;
  totalWrong: number;
  totalScore: number;
  currentStreak: number;
  maxStreak: number;
  operationStats: Record<string, OperationStat>;
  dailyProgress: DailyProgressEntry[];
  lastPlayedAt?: string;
}

export interface OperationStat {
  operation: string;
  totalQuestions: number;
  totalCorrect: number;
  totalScore: number;
}

export interface DailyProgressEntry {
  date: string;
  questionsAnswered: number;
  correctAnswers: number;
  score: number;
}

@Injectable()
export class StatisticsService {
  private readonly logger = new Logger(StatisticsService.name);
  private readonly inMemoryStats = new Map<string, UserStatistics>();

  constructor(
    @Inject('FIRESTORE') private readonly firestore: FirebaseFirestore.Firestore | null,
  ) {}

  async getUserStatistics(userId: string): Promise<UserStatistics> {
    if (this.firestore) {
      const doc = await this.firestore.collection('user_statistics').doc(userId).get();
      if (doc.exists) {
        return { userId, ...doc.data() } as UserStatistics;
      }
    }

    const cached = this.inMemoryStats.get(userId);
    if (cached) return cached;

    // Return default empty stats
    return this.createDefaultStats(userId);
  }

  async updateStatistics(
    userId: string,
    update: {
      operation: string;
      isCorrect: boolean;
      score: number;
    },
  ): Promise<void> {
    const stats = await this.getUserStatistics(userId);

    stats.totalQuestions += 1;
    if (update.isCorrect) {
      stats.totalCorrect += 1;
      stats.totalScore += update.score;
      stats.currentStreak += 1;
      if (stats.currentStreak > stats.maxStreak) {
        stats.maxStreak = stats.currentStreak;
      }
    } else {
      stats.totalWrong += 1;
      stats.currentStreak = 0;
    }

    // Update operation-specific stats
    const opStats = stats.operationStats[update.operation] || {
      operation: update.operation,
      totalQuestions: 0,
      totalCorrect: 0,
      totalScore: 0,
    };
    opStats.totalQuestions += 1;
    if (update.isCorrect) {
      opStats.totalCorrect += 1;
      opStats.totalScore += update.score;
    }
    stats.operationStats[update.operation] = opStats;

    // Update today's daily progress
    stats.dailyProgress = this.updateDailyProgress(
      stats.dailyProgress,
      update.isCorrect,
      update.score,
    );

    stats.lastPlayedAt = new Date().toISOString();

    await this.saveStats(userId, stats);
  }

  /**
   * Record a completed game session (batch update, more efficient than per-answer updates)
   */
  async recordSession(
    userId: string,
    session: {
      operation: string;
      correct: number;
      wrong: number;
      score: number;
      bestCombo: number;
      hintsUsed?: number;
    },
  ): Promise<void> {
    const stats = await this.getUserStatistics(userId);
    const total = session.correct + session.wrong;

    stats.totalQuestions += total;
    stats.totalCorrect += session.correct;
    stats.totalWrong += session.wrong;
    stats.totalScore += session.score;

    // Update streak based on performance (>=50% correct continues streak)
    const sessionAccuracy = total > 0 ? session.correct / total : 0;
    if (sessionAccuracy >= 0.5) {
      stats.currentStreak += 1;
      if (stats.currentStreak > stats.maxStreak) {
        stats.maxStreak = stats.currentStreak;
      }
    } else {
      stats.currentStreak = 0;
    }

    // Update operation stats
    const opStats = stats.operationStats[session.operation] || {
      operation: session.operation,
      totalQuestions: 0,
      totalCorrect: 0,
      totalScore: 0,
    };
    opStats.totalQuestions += total;
    opStats.totalCorrect += session.correct;
    opStats.totalScore += session.score;
    stats.operationStats[session.operation] = opStats;

    // Update today's progress
    const today = new Date().toISOString().split('T')[0];
    const todayEntry = stats.dailyProgress.find((p) => p.date === today);
    if (todayEntry) {
      todayEntry.questionsAnswered += total;
      todayEntry.correctAnswers += session.correct;
      todayEntry.score += session.score;
    } else {
      stats.dailyProgress.push({
        date: today,
        questionsAnswered: total,
        correctAnswers: session.correct,
        score: session.score,
      });
    }

    // Keep only last 30 days of daily progress
    stats.dailyProgress = stats.dailyProgress
      .sort((a, b) => a.date.localeCompare(b.date))
      .slice(-30);

    stats.lastPlayedAt = new Date().toISOString();

    await this.saveStats(userId, stats);
    this.logger.log(
      `Session recorded for user ${userId}: +${session.correct} correct, +${session.score} score`,
    );
  }

  async updateStreak(userId: string, streak: number): Promise<void> {
    const stats = await this.getUserStatistics(userId);
    stats.currentStreak = streak;
    if (streak > stats.maxStreak) {
      stats.maxStreak = streak;
    }
    await this.saveStats(userId, stats);
  }

  async resetStatistics(userId: string): Promise<void> {
    const defaultStats = this.createDefaultStats(userId);
    await this.saveStats(userId, defaultStats);
    this.logger.warn(`Statistics reset for user ${userId}`);
  }

  // ─── Private Helpers ─────────────────────────────────────────────────────────

  private createDefaultStats(userId: string): UserStatistics {
    return {
      userId,
      totalQuestions: 0,
      totalCorrect: 0,
      totalWrong: 0,
      totalScore: 0,
      currentStreak: 0,
      maxStreak: 0,
      operationStats: {
        addition: { operation: 'addition', totalQuestions: 0, totalCorrect: 0, totalScore: 0 },
        subtraction: { operation: 'subtraction', totalQuestions: 0, totalCorrect: 0, totalScore: 0 },
        multiplication: { operation: 'multiplication', totalQuestions: 0, totalCorrect: 0, totalScore: 0 },
        division: { operation: 'division', totalQuestions: 0, totalCorrect: 0, totalScore: 0 },
        mixed: { operation: 'mixed', totalQuestions: 0, totalCorrect: 0, totalScore: 0 },
      },
      dailyProgress: this.generateLast7DaysEmpty(),
    };
  }

  private async saveStats(userId: string, stats: UserStatistics): Promise<void> {
    if (this.firestore) {
      try {
        await this.firestore
          .collection('user_statistics')
          .doc(userId)
          .set(stats, { merge: true });
      } catch (error) {
        this.logger.error(`Failed to save stats to Firestore: ${error}`);
        // Fall back to in-memory
        this.inMemoryStats.set(userId, stats);
      }
    } else {
      this.inMemoryStats.set(userId, stats);
    }
  }

  private updateDailyProgress(
    progress: DailyProgressEntry[],
    isCorrect: boolean,
    score: number,
  ): DailyProgressEntry[] {
    const today = new Date().toISOString().split('T')[0];
    const existing = progress.find((p) => p.date === today);

    if (existing) {
      existing.questionsAnswered += 1;
      if (isCorrect) {
        existing.correctAnswers += 1;
        existing.score += score;
      }
    } else {
      progress.push({
        date: today,
        questionsAnswered: 1,
        correctAnswers: isCorrect ? 1 : 0,
        score: isCorrect ? score : 0,
      });
    }

    // Keep only last 30 days
    return progress.sort((a, b) => a.date.localeCompare(b.date)).slice(-30);
  }

  private generateLast7DaysEmpty(): DailyProgressEntry[] {
    return Array.from({ length: 7 }, (_, i) => {
      const date = new Date();
      date.setDate(date.getDate() - (6 - i));
      return {
        date: date.toISOString().split('T')[0],
        questionsAnswered: 0,
        correctAnswers: 0,
        score: 0,
      };
    });
  }
}
