import { Injectable, Inject, Logger } from '@nestjs/common';
import { v4 as uuidv4 } from 'uuid';
import { StatisticsService } from '../statistics/statistics.service';

export interface GameSession {
  id: string;
  userId: string;
  level: number;
  operation: string;
  difficulty: string;
  score: number;
  correct: number;
  wrong: number;
  hintsUsed: number;
  bestCombo: number;
  totalTimeSeconds: number;
  startedAt: string;
  finishedAt?: string;
  isCompleted: boolean;
}

export interface AnswerRecord {
  id: string;
  userId: string;
  sessionId: string;
  questionId: string;
  operation: string;
  operand1: number;
  operand2: number;
  correctAnswer: number;
  userAnswer: number;
  isCorrect: boolean;
  attempt: number;
  usedHint: boolean;
  responseTimeMs: number;
  createdAt: string;
}

@Injectable()
export class GameService {
  private readonly logger = new Logger(GameService.name);
  private readonly sessions = new Map<string, GameSession>();
  private readonly answers: AnswerRecord[] = [];

  constructor(
    @Inject('FIRESTORE') private readonly firestore: FirebaseFirestore.Firestore | null,
    private readonly statisticsService: StatisticsService,
  ) {}

  async createSession(data: {
    userId: string;
    level: number;
    operation: string;
    difficulty: string;
  }): Promise<GameSession> {
    const session: GameSession = {
      id: uuidv4(),
      ...data,
      score: 0,
      correct: 0,
      wrong: 0,
      hintsUsed: 0,
      bestCombo: 0,
      totalTimeSeconds: 0,
      startedAt: new Date().toISOString(),
      isCompleted: false,
    };

    if (this.firestore) {
      await this.firestore.collection('game_sessions').doc(session.id).set(session);
    } else {
      this.sessions.set(session.id, session);
    }
    this.logger.log(`Game session created: ${session.id} for user ${data.userId}`);
    return session;
  }

  async finishSession(
    sessionId: string,
    updates: {
      score: number;
      correct: number;
      wrong: number;
      hintsUsed: number;
      bestCombo: number;
      totalTimeSeconds: number;
    },
  ): Promise<GameSession | null> {
    const finishedData = {
      ...updates,
      finishedAt: new Date().toISOString(),
      isCompleted: true,
    };

    let session: GameSession | null = null;

    if (this.firestore) {
      await this.firestore.collection('game_sessions').doc(sessionId).update(finishedData);
      const doc = await this.firestore.collection('game_sessions').doc(sessionId).get();
      if (!doc.exists) return null;
      session = { id: doc.id, ...doc.data() } as GameSession;
    } else {
      const existing = this.sessions.get(sessionId);
      if (!existing) return null;
      const updated = { ...existing, ...finishedData };
      this.sessions.set(sessionId, updated);
      session = updated;
    }

    // ✅ Update statistics when session finishes
    if (session && session.userId) {
      try {
        await this.statisticsService.recordSession(session.userId, {
          operation: session.operation,
          correct: updates.correct,
          wrong: updates.wrong,
          score: updates.score,
          bestCombo: updates.bestCombo,
          hintsUsed: updates.hintsUsed,
        });
        this.logger.log(
          `Statistics updated for user ${session.userId} after session ${sessionId}`,
        );
      } catch (error) {
        this.logger.error(`Failed to update statistics for session ${sessionId}: ${error}`);
        // Don't throw - session finish should succeed even if stats update fails
      }
    }

    return session;
  }

  async recordAnswer(data: Omit<AnswerRecord, 'id' | 'createdAt'>): Promise<AnswerRecord> {
    const record: AnswerRecord = {
      id: uuidv4(),
      ...data,
      createdAt: new Date().toISOString(),
    };

    if (this.firestore) {
      await this.firestore.collection('answer_history').doc(record.id).set(record);
    } else {
      this.answers.push(record);
    }

    // ✅ Update statistics per-answer for real-time tracking
    try {
      await this.statisticsService.updateStatistics(data.userId, {
        operation: data.operation,
        isCorrect: data.isCorrect,
        score: data.isCorrect ? 10 : 0, // Base score per correct answer
      });
    } catch (error) {
      this.logger.error(`Failed to update per-answer statistics: ${error}`);
    }

    return record;
  }

  async getUserSessions(userId: string, limit = 10): Promise<GameSession[]> {
    if (this.firestore) {
      const snapshot = await this.firestore
        .collection('game_sessions')
        .where('userId', '==', userId)
        .orderBy('startedAt', 'desc')
        .limit(limit)
        .get();
      return snapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() } as GameSession));
    }
    return Array.from(this.sessions.values())
      .filter((s) => s.userId === userId)
      .slice(0, limit);
  }
}
